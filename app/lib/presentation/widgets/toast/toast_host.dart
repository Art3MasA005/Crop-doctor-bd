import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../theme/app_layout.dart';
import 'toast_controller.dart';
import 'toast_view.dart';

/// Draws the current toast above every screen, top centre at --top + 6.
///
/// It sits above the Navigator, so a toast started together with a screen
/// change (e.g. "Signed in as ...") keeps playing through the transition.
class ToastHost extends ConsumerWidget {
  const ToastHost({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(toastControllerProvider);
    return Stack(
      children: [
        child,
        ValueListenableBuilder<ToastMessage?>(
          valueListenable: controller,
          builder: (context, message, _) {
            if (message == null) return const SizedBox.shrink();
            return Positioned(
              top: topInset(context) + AppSpace.topInsetExtra,
              left: 16,
              right: 16,
              child: Center(
                child: ToastView(
                  key: ValueKey(message.serial),
                  message: message,
                  onDone: () => controller.dismiss(message),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
