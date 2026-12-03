@Tags(['design'])
library;

import 'package:crop_disease_detector/presentation/features/splash/splash_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

/// Renders the splash at the six instants the handoff captured
/// (`screens/01-splash-NNNNms.jpg`), for side-by-side comparison.
///
///   flutter test --tags design --update-goldens
///
/// writes `test/design/goldens/splash_NNNN.png` at the 390 x 844 design frame; scale 2x
/// to lay it beside the design screenshots.
void main() {
  setUpAll(loadAppFonts);

  for (final ms in [250, 600, 1000, 1350, 1800, 2400]) {
    testWidgets('splash at $ms ms', (tester) async {
      useDesignSurface(tester);
      await tester.pumpWidget(testHost(const SplashScreen()));
      await tester.pump(Duration(milliseconds: ms));
      await expectLater(find.byType(SplashScreen), matchesGoldenFile('goldens/splash_$ms.png'));
    });
  }
}
