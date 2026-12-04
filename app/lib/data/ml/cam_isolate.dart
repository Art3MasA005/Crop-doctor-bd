import 'dart:async';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

import 'image_preprocessing.dart';
import 'inference_isolate.dart' show OutputQuantisation;

class _CamRequest {
  const _CamRequest(this.replyTo, this.imageBytes, this.classIndex);
  final SendPort replyTo;
  final Uint8List imageBytes;
  final int classIndex;
}

class _CamInit {
  const _CamInit(this.replyTo, this.modelBytes, this.inputSize);
  final SendPort replyTo;
  final Uint8List modelBytes;
  final int inputSize;
}

/// One class's raw map, before it becomes an AttentionMap on the main isolate.
class CamResult {
  const CamResult({
    required this.rows,
    required this.columns,
    required this.values,
    required this.photoWidth,
    required this.photoHeight,
    required this.latencyMs,
  });

  final int rows;
  final int columns;
  final List<double> values;
  final int photoWidth;
  final int photoHeight;
  final int latencyMs;
}

/// Runs the Grad-CAM model (`model_cam.tflite`) off the main isolate.
///
/// A separate model rather than a second output on the classifier: the
/// published test_field numbers belong to `model.tflite`, and this one's
/// probabilities come from a differently fused head. It is only asked to
/// draw the map for a class the classifier already named.
class CamIsolate {
  CamIsolate._(this._sendPort, this._isolate);

  final SendPort _sendPort;
  final Isolate _isolate;

  static const _timeout = Duration(seconds: 30);

  static Future<CamIsolate> spawn({required String modelAsset, required int inputSize}) async {
    final modelBytes = (await rootBundle.load(modelAsset)).buffer.asUint8List();
    final ready = ReceivePort();
    final isolate = await Isolate.spawn(_entryPoint, _CamInit(ready.sendPort, modelBytes, inputSize));
    final first = await ready.first;
    if (first is! SendPort) {
      isolate.kill(priority: Isolate.immediate);
      throw StateError('Grad-CAM model could not load: $first');
    }
    return CamIsolate._(first, isolate);
  }

  Future<CamResult> run(Uint8List imageBytes, int classIndex) async {
    final reply = ReceivePort();
    _sendPort.send(_CamRequest(reply.sendPort, imageBytes, classIndex));
    final Object? result;
    try {
      result = await reply.first.timeout(_timeout);
    } finally {
      reply.close();
    }
    if (result is! CamResult) throw Exception('Grad-CAM failed: $result');
    return result;
  }

  void dispose() => _isolate.kill(priority: Isolate.immediate);

  // ----------------------------------------------------------------------- //
  static void _entryPoint(_CamInit init) {
    final Interpreter interpreter;
    try {
      interpreter = Interpreter.fromBuffer(init.modelBytes);
    } catch (e) {
      init.replyTo.send('$e');
      return;
    }

    // Output order in a TFLite file is not guaranteed; the map is the rank-4
    // one ([1, h, w, classes]), the probabilities rank-2. As in
    // InferenceIsolate, copy everything out of the tensors now: a Tensor
    // handle read after `run` can return garbage quantisation params.
    final outputs = interpreter.getOutputTensors();
    final camIndex = outputs.indexWhere((t) => t.shape.length == 4);
    final probsIndex = outputs.indexWhere((t) => t.shape.length == 2);
    if (camIndex < 0 || probsIndex < 0) {
      init.replyTo.send('Expected a [1,h,w,C] map and [1,C] probabilities, got ${[for (final t in outputs) t.shape]}');
      return;
    }
    final camShape = List<int>.of(outputs[camIndex].shape);
    final probsShape = List<int>.of(outputs[probsIndex].shape);
    final quantised = interpreter.getInputTensor(0).type == TensorType.uint8;
    final camQuantisation = OutputQuantisation.of(outputs[camIndex].params);

    final inbox = ReceivePort();
    init.replyTo.send(inbox.sendPort);

    inbox.listen((message) {
      if (message is! _CamRequest) return;
      final watch = Stopwatch()..start();
      try {
        final input = preprocessPhoto(message.imageBytes, init.inputSize, quantised: quantised);
        final cam = _zeros(camShape, quantised: quantised);
        interpreter.runForMultipleInputs([input.tensor], {
          camIndex: cam,
          probsIndex: _zeros(probsShape, quantised: quantised),
        });
        final values = camChannel(cam, message.classIndex, quantised ? camQuantisation : null);
        watch.stop();
        message.replyTo.send(
          CamResult(
            rows: camShape[1],
            columns: camShape[2],
            values: values,
            photoWidth: input.photoWidth,
            photoHeight: input.photoHeight,
            latencyMs: watch.elapsedMilliseconds,
          ),
        );
      } catch (e) {
        message.replyTo.send('$e');
      }
    });
  }

  static Object _zeros(List<int> shape, {required bool quantised}) {
    Object build(int depth) => depth == shape.length - 1
        ? (quantised ? List<int>.filled(shape[depth], 0) : List<double>.filled(shape[depth], 0))
        : List.generate(shape[depth], (_) => build(depth + 1));
    return build(0);
  }
}

/// One class's map out of the model's `[1][h][w][classes]` output, row-major
/// and dequantised. [quantisation] is null for a float model.
List<double> camChannel(Object output, int classIndex, OutputQuantisation? quantisation) {
  final rows = (output as List).first as List;
  return [
    for (final row in rows)
      for (final cell in row as List)
        quantisation == null
            ? ((cell as List)[classIndex] as num).toDouble()
            : quantisation.dequantise([(cell as List)[classIndex] as int]).single,
  ];
}
