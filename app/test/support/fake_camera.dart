import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:crop_disease_detector/domain/entities/prediction.dart';
import 'package:crop_disease_detector/domain/repositories/disease_classifier.dart';
import 'package:crop_disease_detector/domain/repositories/photo_store.dart';
import 'package:crop_disease_detector/presentation/device/leaf_camera.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// A 4 x 4 field-green PNG: what the fake camera "takes".
final fakePhoto = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAQAAAAECAIAAAAmkwkpAAAAE0lEQVR4nGNcfLSaAQaY4Cy8HABfggHrjTFV8AAAAABJRU5ErkJggg==',
);

/// Shows the prototype's camera scene (the `.field` gradient and the potato
/// cut-out held where `.subject` sits) instead of a live preview.
class FakeLeafCamera implements LeafCamera {
  FakeLeafCamera({this.result = CameraStart.ready});

  final CameraStart result;
  bool torch = false;

  @override
  Future<CameraStart> start() async => result;

  @override
  Widget buildPreview() => const _FieldScene();

  @override
  Future<bool> setTorch({required bool on}) async => torch = on;

  @override
  Future<Uint8List> capture() async => fakePhoto;

  @override
  Future<void> pausePreview() async {}

  @override
  Future<void> resumePreview() async {}

  @override
  Future<void> stop() async {}
}

class _FieldScene extends StatelessWidget {
  const _FieldScene();

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top + 6;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFDCEAC6), Color(0xFFA3C57B), Color(0xFF80704F)],
          stops: [0, 0.55, 1],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: top + 70,
            left: 0,
            right: 0,
            height: 330,
            child: Center(
              child: SizedBox(width: 290, child: SvgPicture.asset('assets/svg/cutout-potato-late-blight.svg')),
            ),
          ),
        ],
      ),
    );
  }
}

/// Answers with [prediction] once [reply] completes (immediately if null).
class FakeClassifier implements DiseaseClassifier {
  FakeClassifier(this.prediction, {this.reply});

  final Prediction prediction;
  final Completer<void>? reply;

  @override
  Future<Prediction> classify(Uint8List imageBytes) async {
    await reply?.future;
    return prediction;
  }

  @override
  void dispose() {}
}

class FakePhotoStore implements PhotoStore {
  @override
  Future<String> save(String id, Uint8List bytes) async => '/fake/$id.jpg';
}

class FakePermissionHelp implements CameraPermissionHelp {
  @override
  Future<bool> canAskAgain() async => true;

  @override
  Future<void> openAppSettings() async {}
}

class FakeGallery implements GalleryPicker {
  @override
  Future<Uint8List?> pick() async => null;
}
