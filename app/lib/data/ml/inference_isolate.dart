import 'dart:async';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

/// Request sent to the inference isolate: raw encoded image bytes (JPEG/PNG).
class _InferRequest {
  const _InferRequest(this.replyTo, this.imageBytes);
  final SendPort replyTo;
  final Uint8List imageBytes;
}

class _IsolateInit {
  const _IsolateInit(this.replyTo, this.modelBytes, this.inputSize);
  final SendPort replyTo;
  final Uint8List modelBytes;
  final int inputSize;
}

/// Raw model output plus the time it took, before it is turned into a
/// [Prediction] on the main isolate.
class InferenceResult {
  const InferenceResult(this.scores, this.latencyMs);
  final List<double> scores;
  final int latencyMs;
}

/// Runs TFLite off the main isolate.
///
/// A 7.5MB INT8 EfficientNetV2-B0 takes long enough that running it on the UI
/// isolate drops frames on exactly the mid-range hardware this app targets.
class InferenceIsolate {
  InferenceIsolate._(this._sendPort, this._isolate);

  final SendPort _sendPort;
  final Isolate _isolate;

  static Future<InferenceIsolate> spawn({required String modelAsset, required int inputSize}) async {
    // The model is loaded here and shipped as bytes: an Isolate cannot reach
    // the asset bundle, which lives on the platform thread.
    final modelData = await rootBundle.load(modelAsset);
    final modelBytes = modelData.buffer.asUint8List();

    final ready = ReceivePort();
    final isolate = await Isolate.spawn(_entryPoint, _IsolateInit(ready.sendPort, modelBytes, inputSize));
    // The isolate answers with its inbox, or with the reason it could not
    // load the model. Without that second case a broken model would leave
    // this await hanging forever and the app could never say so.
    final first = await ready.first;
    if (first is! SendPort) {
      isolate.kill(priority: Isolate.immediate);
      throw StateError('Model could not load: $first');
    }
    return InferenceIsolate._(first, isolate);
  }

  /// Far above a real inference (well under a second); only reached if the
  /// isolate has died, so the caller fails instead of waiting forever.
  static const _timeout = Duration(seconds: 30);

  Future<InferenceResult> run(Uint8List imageBytes) async {
    final reply = ReceivePort();
    _sendPort.send(_InferRequest(reply.sendPort, imageBytes));
    final Object? result;
    try {
      result = await reply.first.timeout(_timeout);
    } finally {
      reply.close();
    }
    if (result is Object && result is! InferenceResult) {
      throw Exception('Inference failed: $result');
    }
    return result as InferenceResult;
  }

  void dispose() => _isolate.kill(priority: Isolate.immediate);

  // ----------------------------------------------------------------------- //
  static void _entryPoint(_IsolateInit init) {
    final Interpreter interpreter;
    try {
      interpreter = Interpreter.fromBuffer(init.modelBytes);
    } catch (e) {
      init.replyTo.send('$e');
      return;
    }
    final inbox = ReceivePort();
    init.replyTo.send(inbox.sendPort);

    // Read everything needed from the tensors now, as plain values, and keep
    // no Tensor across calls. A Tensor wraps a native pointer that
    // `interpreter.run` invalidates: measured on the emulator, the output's
    // `params.scale` read through a handle fetched before the first run came
    // back as -1.7e38, 0.0 or NaN from the second scan on, so every
    // confidence after the first was garbage.
    final isQuantised = interpreter.getInputTensor(0).type == TensorType.uint8;
    final outputTensor = interpreter.getOutputTensor(0);
    final numClasses = outputTensor.shape.last;
    final quantisation = OutputQuantisation.of(outputTensor.params);

    inbox.listen((message) {
      if (message is! _InferRequest) return;
      final watch = Stopwatch()..start();
      try {
        final input = _preprocess(message.imageBytes, init.inputSize, quantised: isQuantised);

        final Object output = isQuantised ? [List<int>.filled(numClasses, 0)] : [List<double>.filled(numClasses, 0)];
        interpreter.run(input, output);

        final raw = (output as List).first as List;
        final scores = isQuantised ? quantisation.dequantise(raw.cast<int>()) : raw.cast<double>();

        watch.stop();
        message.replyTo.send(InferenceResult(scores, watch.elapsedMilliseconds));
      } catch (e) {
        message.replyTo.send('$e');
      }
    });
  }

  /// Decode and resize only.
  ///
  /// **The pixel values are NOT normalised, and must never be.** The Keras
  /// model was built with `include_preprocessing=True`, so rescaling and
  /// normalisation are baked into the graph and the exported model expects raw
  /// 0-255 input (see `assets/models/model_metadata.json`, which records
  /// `"input_range": "[0, 255]"`). Dividing by 255 here would silently destroy
  /// accuracy without throwing -- it is the single most likely integration bug
  /// in this project.
  static Object _preprocess(Uint8List bytes, int size, {required bool quantised}) {
    final raw = img.decodeImage(bytes);
    if (raw == null) throw const FormatException('Undecodable image');

    // Apply the EXIF orientation flag. Android stores most captures rotated
    // with a flag rather than rotating the pixels, so without this the model
    // sees a sideways leaf while the user sees an upright one.
    final decoded = img.bakeOrientation(raw);

    // `average` (box filter), NOT `linear`.
    //
    // Training and evaluation resize with tf.image.resize(antialias=True), and
    // a phone photo is downscaled by more than 10x to reach 224px. Plain
    // bilinear point-samples that reduction and aliases away exactly the
    // fine-grained texture the diseases are distinguished by. Measured on 12
    // held-out field images: mean confidence 0.649 antialiased vs 0.609
    // without, and 6 of the 12 dropped below the 0.60 threshold -- i.e. half
    // of them would reach the user as "not sure" purely from this line.
    final resized = img.copyResize(decoded, width: size, height: size, interpolation: img.Interpolation.average);

    if (quantised) {
      final buffer = List.generate(
        1,
        (_) => List.generate(
          size,
          (y) => List.generate(size, (x) {
            final p = resized.getPixel(x, y);
            return <int>[p.r.toInt(), p.g.toInt(), p.b.toInt()];
          }),
        ),
      );
      return buffer;
    }

    return List.generate(
      1,
      (_) => List.generate(
        size,
        (y) => List.generate(size, (x) {
          final p = resized.getPixel(x, y);
          // Cast to double, do NOT scale.
          return <double>[p.r.toDouble(), p.g.toDouble(), p.b.toDouble()];
        }),
      ),
    );
  }
}

/// The output's scale and zero-point, copied out of the tensor once.
///
/// uint8 outputs carry a scale/zero-point; without applying them the
/// "probabilities" are 0-255 integers and every threshold comparison is
/// meaningless.
class OutputQuantisation {
  const OutputQuantisation(this.scale, this.zeroPoint);

  factory OutputQuantisation.of(QuantizationParams params) =>
      OutputQuantisation(params.scale == 0 ? 1.0 / 255.0 : params.scale, params.zeroPoint);

  final double scale;
  final int zeroPoint;

  List<double> dequantise(List<int> raw) => [for (final v in raw) (v - zeroPoint) * scale];
}
