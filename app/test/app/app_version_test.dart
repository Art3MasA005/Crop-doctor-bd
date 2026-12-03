import 'dart:io';

import 'package:crop_disease_detector/app/app_version.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Settings → About shows the version pubspec.yaml declares', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final declared = RegExp(r'^version:\s*([^\s+]+)', multiLine: true).firstMatch(pubspec)?.group(1);
    expect(declared, isNotNull, reason: 'pubspec.yaml has no version line');
    expect(appVersion, declared, reason: 'update lib/app/app_version.dart when the pubspec version changes');
  });
}
