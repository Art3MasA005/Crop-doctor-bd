import 'package:crop_disease_detector/domain/entities/certainty.dart';
import 'package:crop_disease_detector/domain/entities/crop.dart';
import 'package:crop_disease_detector/domain/entities/disease_guidance.dart';
import 'package:crop_disease_detector/domain/entities/scan_record.dart';
import 'package:crop_disease_detector/domain/repositories/disease_guidance_repository.dart';
import 'package:crop_disease_detector/presentation/features/result/widgets/diagnosis_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

class _OneClassGuidance implements DiseaseGuidanceRepository {
  const _OneClassGuidance(this.classId, this.guidance);

  final String classId;
  final DiseaseGuidance guidance;

  @override
  Future<DiseaseGuidance> forClass(String id) async => id == classId ? guidance : DiseaseGuidance.none;
}

const _cite = Citation(publisher: 'BRRI', title: 'Adhunik Dhaner Chash', at: 'p. 86');

/// The result sheet's "What to do" pill must agree with the detail screen: it
/// may only say "Not verified yet" when no sourced treatment exists.
void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpSheet(WidgetTester tester, DiseaseGuidanceRepository guidance) async {
    useDesignSurface(tester);
    await tester.pumpWidget(
      testHost(
        DiagnosisSheet(
          diagnosis: const Diagnosis(
            classId: 'rice___bacterial_leaf_blight',
            crop: Crop.rice,
            certainty: Certainty.fairlySure,
          ),
          alternatives: const [],
          notes: const [],
          expanded: false,
          othersOpen: false,
          onToggleExpanded: () {},
          onToggleOthers: () {},
          onDetails: () {},
          onScanAnother: () {},
        ),
        guidance: guidance,
      ),
    );
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('sourced treatment points to it instead of "Not verified yet"', (tester) async {
    const sourced = DiseaseGuidance(cultural: [Guidance('Apply potash.', _cite)]);
    await pumpSheet(tester, const _OneClassGuidance('rice___bacterial_leaf_blight', sourced));
    expect(find.text('See sourced treatment'), findsOneWidget);
    expect(find.text('Not verified yet'), findsNothing);
  });

  testWidgets('without a sourced treatment it still says "Not verified yet"', (tester) async {
    const symptomsOnly = DiseaseGuidance(symptoms: Guidance('Leaf tips dry.', _cite));
    await pumpSheet(tester, const _OneClassGuidance('rice___bacterial_leaf_blight', symptomsOnly));
    expect(find.text('Not verified yet'), findsOneWidget);
    expect(find.text('See sourced treatment'), findsNothing);
  });
}
