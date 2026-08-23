import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import 'providers.dart';
import 'result_screen.dart';
import 'theme/colors.dart';
import 'theme/typography.dart';

class CameraScreen extends ConsumerStatefulWidget {
  const CameraScreen({super.key});

  @override
  ConsumerState<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends ConsumerState<CameraScreen> {
  CameraController? _controller;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _error = 'ক্যামেরা পাওয়া যায়নি');
        return;
      }
      final controller = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) return;
      setState(() => _controller = controller);
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _capture() async {
    final controller = _controller;
    if (controller == null || _busy) return;
    final shot = await _guarded(() => controller.takePicture());
    if (shot != null) await _classifyAndShow(shot.path);
  }

  /// Gallery import. Also the practical way to test the model against a known
  /// image: a screenshot of a dataset photo goes through the identical code
  /// path as a capture, so a disagreement points at the model rather than at
  /// the camera.
  Future<void> _pickFromGallery() async {
    if (_busy) return;
    final picked = await _guarded(
      () => ImagePicker().pickImage(source: ImageSource.gallery),
    );
    if (picked != null) await _classifyAndShow(picked.path);
  }

  Future<T?> _guarded<T>(Future<T?> Function() action) async {
    setState(() => _busy = true);
    try {
      return await action();
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
      return null;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _classifyAndShow(String path) async {
    setState(() => _busy = true);
    try {
      final bytes = await File(path).readAsBytes();
      await ref.read(predictionProvider.notifier).classify(bytes);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ResultScreen(imagePath: path)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;

    return Scaffold(
      backgroundColor: AppColors.ink,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: switch ((controller, _error)) {
                (_, final String e) => _Message(text: e),
                (final CameraController c, _) => Stack(
                    fit: StackFit.expand,
                    children: [
                      CameraPreview(c),
                      const _FramingGuide(),
                    ],
                  ),
                _ => const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.surface,
                    ),
                  ),
              },
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpace.screenPadding,
                horizontal: AppSpace.screenPadding,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _GalleryButton(
                        busy: _busy,
                        onTap: _pickFromGallery,
                      ),
                    ),
                  ),
                  _ShutterButton(busy: _busy, onTap: _capture),
                  // Balances the row so the shutter stays centred.
                  const Expanded(child: SizedBox()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Fill the frame with one leaf" -- the single biggest driver of a usable
/// photo, and cheaper than any model change.
class _FramingGuide extends StatelessWidget {
  const _FramingGuide();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.surface.withAlpha(180), width: 2),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: AppSpace.cardGap),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.ink.withAlpha(160),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              'একটি পাতা ফ্রেমে ভরে তুলুন',
              style: AppType.label.copyWith(color: AppColors.surface),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShutterButton extends StatelessWidget {
  const _ShutterButton({required this.busy, required this.onTap});

  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'ছবি তুলুন',
      child: GestureDetector(
        onTap: busy ? null : onTap,
        child: Container(
          width: AppSpace.shutter,
          height: AppSpace.shutter,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: busy ? AppColors.inkSoft : AppColors.surface,
            border: Border.all(color: AppColors.surface, width: 4),
          ),
          child: busy
              ? const Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: AppColors.surface,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class _GalleryButton extends StatelessWidget {
  const _GalleryButton({required this.busy, required this.onTap});

  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'গ্যালারি থেকে ছবি বাছুন',
      child: InkWell(
        onTap: busy ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          // 56dp, matching the minimum touch target for wet fingers.
          width: AppSpace.touchTarget,
          height: AppSpace.touchTarget,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.surface.withAlpha(150)),
          ),
          child: Icon(
            Icons.photo_library_outlined,
            color: busy
                ? AppColors.surface.withAlpha(90)
                : AppColors.surface,
            size: 26,
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.screenPadding),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: AppType.body.copyWith(color: AppColors.surface),
          ),
        ),
      );
}
