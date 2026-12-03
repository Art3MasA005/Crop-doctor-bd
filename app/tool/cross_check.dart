import 'dart:convert';
import 'dart:io';

import 'package:crop_disease_detector/data/ml/inference_isolate.dart';
import 'package:flutter/widgets.dart';
import 'package:path_provider/path_provider.dart';

/// Scores every image in the app's `files/xcheck/` folder on the device, with
/// the same [InferenceIsolate] the app uses, and logs one `XCHECK {json}`
/// line per image for comparison with `scripts/predict.py` (TASKS M2).
///
///   flutter build apk --debug -t tool/cross_check.dart
///   adb install -r build/app/outputs/flutter-apk/app-debug.apk
///   adb shell "cat /data/local/tmp/01.jpg | run-as APP_ID sh -c 'mkdir -p files/xcheck; cat > files/xcheck/01.jpg'"
///   adb shell am start -n APP_ID/.MainActivity
///   adb logcat -s flutter | grep XCHECK
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final dir = Directory('${(await getApplicationSupportDirectory()).path}/xcheck');
  final files = dir.existsSync()
      ? (dir.listSync().whereType<File>().toList()..sort((a, b) => a.path.compareTo(b.path)))
      : <File>[];

  final isolate = await InferenceIsolate.spawn(modelAsset: 'assets/models/model.tflite', inputSize: 224);
  for (final file in files) {
    final result = await isolate.run(file.readAsBytesSync());
    final name = file.uri.pathSegments.last;
    // NaN is not valid JSON; log it as null so one bad image does not stop the run.
    final probs = [for (final s in result.scores) s.isFinite ? s : null];
    debugPrint('XCHECK ${jsonEncode({'file': name, 'latencyMs': result.latencyMs, 'probs': probs})}');
  }
  // The same image again, after every other one: an inference path that
  // degrades over repeated calls shows up here as a mismatch.
  if (files.length > 1) {
    final first = await isolate.run(files.first.readAsBytesSync());
    final again = await isolate.run(files.first.readAsBytesSync());
    final stable = [for (var i = 0; i < first.scores.length; i++) first.scores[i] == again.scores[i]].every((e) => e);
    debugPrint('XCHECK repeat-stable $stable sum=${again.scores.fold<double>(0, (a, b) => a + b)}');
  }
  debugPrint('XCHECK done ${files.length}');
  isolate.dispose();

  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: Text('cross-check: ${files.length} images')),
    ),
  );
}
