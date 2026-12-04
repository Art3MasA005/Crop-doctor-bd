import 'package:crop_disease_detector/presentation/widgets/status_bar_scrim.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Text scrolling under the status bar used to collide with the clock on the
/// disease detail screen. The scrim must cover it then, and only then: over
/// the hero photo it would tint the photo for nothing.
void main() {
  const inset = 48.0;
  const contentTop = 300.0;

  Future<ScrollController> pump(WidgetTester tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(400, 800), padding: EdgeInsets.only(top: inset)),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            children: [
              SingleChildScrollView(controller: controller, child: const SizedBox(height: 3000)),
              StatusBarScrim(controller: controller, contentTop: contentTop),
            ],
          ),
        ),
      ),
    );
    return controller;
  }

  double opacity(WidgetTester tester) => tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

  testWidgets('is hidden while the photo is under the status bar', (tester) async {
    final controller = await pump(tester);
    expect(opacity(tester), 0);
    controller.jumpTo(contentTop - inset - 1);
    await tester.pumpAndSettle();
    expect(opacity(tester), 0);
  });

  testWidgets('covers the status bar once the content reaches it, and covers only that', (tester) async {
    final controller = await pump(tester);
    controller.jumpTo(contentTop - inset + 1);
    await tester.pumpAndSettle();
    expect(opacity(tester), 1);
    expect(tester.getSize(find.byType(StatusBarScrim)).height, lessThan(inset + 20));
  });
}
