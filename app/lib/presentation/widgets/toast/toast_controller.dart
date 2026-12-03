import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ToastIcon { check, info }

@immutable
class ToastMessage {
  const ToastMessage(this.serial, this.text, this.icon);

  /// Increases with every toast so a repeated text still restarts the animation.
  final int serial;
  final String text;
  final ToastIcon icon;
}

/// Shows one toast at a time. A new toast replaces the current one at once,
/// as in the prototype.
class ToastController extends ValueNotifier<ToastMessage?> {
  ToastController() : super(null);

  int _serial = 0;

  void show(String text, {ToastIcon icon = ToastIcon.check}) => value = ToastMessage(++_serial, text, icon);

  void dismiss(ToastMessage message) {
    if (value?.serial == message.serial) value = null;
  }
}

final toastControllerProvider = Provider<ToastController>((ref) {
  final controller = ToastController();
  ref.onDispose(controller.dispose);
  return controller;
});
