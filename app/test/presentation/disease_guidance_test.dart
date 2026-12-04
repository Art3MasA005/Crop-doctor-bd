import 'dart:convert';
import 'dart:io';

import 'package:crop_disease_detector/data/datasources/disease_guidance_codec.dart';
import 'package:crop_disease_detector/data/repositories/asset_disease_guidance_repository.dart';
import 'package:crop_disease_detector/domain/entities/certainty.dart';
import 'package:crop_disease_detector/domain/entities/crop.dart';
import 'package:crop_disease_detector/domain/entities/disease_guidance.dart';
import 'package:crop_disease_detector/domain/entities/language.dart';
import 'package:crop_disease_detector/domain/entities/scan_record.dart';
import 'package:crop_disease_detector/domain/repositories/disease_guidance_repository.dart';
import 'package:crop_disease_detector/presentation/features/detail/disease_detail_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

/// The real diseases_bn.json, read from disk. Loading it through rootBundle
/// in more than one widget test stalled after the first test (observed, cause
/// not pinned down), so the widget tests read the file directly and the asset
/// wiring is checked once below, in real async.
class _FileGuidance implements DiseaseGuidanceRepository {
  final _all = DiseaseGuidanceCodec.decode(
    jsonDecode(File(AssetDiseaseGuidanceRepository.asset).readAsStringSync()) as Map<String, dynamic>,
  );

  @override
  Future<DiseaseGuidance> forClass(String classId) async => _all[classId] ?? DiseaseGuidance.none;
}

/// The detail screen against the real bundled diseases_bn.json.
void main() {
  setUpAll(loadAppFonts);

  test('the content is declared as an asset and loads through the bundle', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final guidance = await AssetDiseaseGuidanceRepository(rootBundle).forClass('rice___tungro');
    expect(guidance.cause?.text, contains('টুংরো ভাইরাসজনিত রোগ'));
  });

  final scrollable = find.descendant(of: find.byType(DiseaseDetailScreen), matching: find.byType(Scrollable));

  Future<void> open(WidgetTester tester, String classId, Crop crop, {Language language = Language.en}) async {
    useDesignSurface(tester);
    await tester.pumpWidget(
      testHost(
        DiseaseDetailScreen(
          diagnosis: Diagnosis(classId: classId, crop: crop, certainty: Certainty.fairlySure),
          certainty: Certainty.fairlySure,
          image: const IllustrationScanImage('assets/svg/cutout-potato-late-blight.svg'),
        ),
        language: language,
        guidance: _FileGuidance(),
      ),
    );
    for (var i = 0; i < 25; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> tapVisible(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 200, scrollable: scrollable);
    await tester.tap(finder);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('sourced guidance shows with the page it is quoted from', (tester) async {
    await open(tester, 'potato___late_blight', Crop.potato);
    expect(find.textContaining('ফাইটোপথোরা ইনফেস্টান্স'), findsOneWidget);
    expect(find.textContaining('কৃষি প্রযুক্তি হাতবই দশম সংস্করণ, পৃ. ২৯'), findsWidgets);
    expect(
      find.text('Guidance is shown in Bangla, quoted word for word from BRRI, BARI, BWMRI and DAE publications.'),
      findsOneWidget,
    );
  });

  testWidgets('chemical advice comes with its dose, source and the cautions', (tester) async {
    await open(tester, 'potato___late_blight', Crop.potato);
    expect(find.textContaining('সিকিউর (২ গ্রাম/লিটার)'), findsNothing);
    await tapVisible(tester, find.text('Chemical'));
    expect(find.textContaining('সিকিউর (২ গ্রাম/লিটার)'), findsOneWidget);
    expect(find.text('Caution'), findsOneWidget);
    expect(find.textContaining('মেটালেক্সিল গোত্রের ছত্রাকনাশক'), findsOneWidget);
    expect(find.text('Source: not added yet'), findsNothing);
  });

  testWidgets('a disease with no disease-specific source is unverified everywhere but when to consult', (tester) async {
    await open(tester, 'tomato___leaf_mold', Crop.tomato);
    expect(find.textContaining('Source: '), findsOneWidget);
    expect(find.textContaining('বিশেষজ্ঞের সুনির্দিষ্ট পরামর্শ ছাড়া'), findsOneWidget);
    expect(find.text('Not verified yet'), findsNWidgets(4));
    // The one quoted sentence is Bangla on an English screen, so it is explained.
    expect(find.textContaining('Guidance is shown in Bangla'), findsOneWidget);
    await tapVisible(tester, find.text('Chemical'));
    expect(find.text('Source: not added yet'), findsOneWidget);
  });

  testWidgets('in Bangla the note about translation is not shown', (tester) async {
    await open(tester, 'rice___tungro', Crop.rice, language: Language.bn);
    expect(find.textContaining('সবুজ পাতাফড়িং এ রোগের বাহক'), findsOneWidget);
    expect(find.textContaining('হুবহু নেওয়া'), findsNothing);
  });
}
