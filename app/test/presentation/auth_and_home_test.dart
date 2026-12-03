import 'package:crop_disease_detector/data/sample/sample_scans.dart';
import 'package:crop_disease_detector/domain/usecases/sign_in.dart';
import 'package:crop_disease_detector/presentation/features/auth/sign_in_screen.dart';
import 'package:crop_disease_detector/presentation/features/home/home_screen.dart';
import 'package:crop_disease_detector/presentation/providers/dependencies.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 25; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('verification on: an empty form shows both field errors', (tester) async {
    useDesignSurface(tester);
    await tester.pumpWidget(testHost(const SignInScreen()));
    await settle(tester);
    await tester.tap(find.text('Sign in').first);
    await settle(tester);
    expect(find.text('Enter a valid Bangladeshi mobile number'), findsOneWidget);
    expect(find.text('Use at least 6 characters'), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('verification off: any number and password reach Home', (tester) async {
    useDesignSurface(tester);
    await tester.pumpWidget(
      testHost(const SignInScreen(), overrides: [signInPolicyProvider.overrideWithValue(SignInPolicy.acceptAny)]),
    );
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, '12');
    await tester.tap(find.text('Sign in').first);
    await settle(tester);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Hi, there'), findsOneWidget);
  });

  testWidgets('Home never shows a raw confidence percentage', (tester) async {
    useDesignSurface(tester);
    await tester.pumpWidget(testHost(const HomeScreen(), scans: sampleScans()));
    await settle(tester);
    expect(find.text('Late Blight'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
  });

  testWidgets('a refused scan shows its refusal title, never a disease name', (tester) async {
    useDesignSurface(tester);
    await tester.pumpWidget(testHost(const HomeScreen(), scans: sampleScans().skip(3).toList()));
    await settle(tester);
    expect(find.text("This doesn't look like a leaf"), findsOneWidget);
    expect(find.textContaining('Blight'), findsNothing);
  });

  testWidgets('first launch shows the empty state', (tester) async {
    useDesignSurface(tester);
    await tester.pumpWidget(testHost(const HomeScreen()));
    await settle(tester);
    expect(find.text('No scans yet'), findsOneWidget);
  });
}
