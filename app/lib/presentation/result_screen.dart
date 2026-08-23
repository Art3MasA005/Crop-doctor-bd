import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/prediction.dart';
import 'providers.dart';
import 'theme/colors.dart';
import 'theme/typography.dart';
import 'uncertain_screen.dart';
import 'widgets/certainty_band.dart';

class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key, required this.imagePath});

  final String imagePath;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(predictionProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: AppColors.surface,
        title: Text('ফলাফল', style: AppType.title),
      ),
      body: state.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => _ErrorBody(message: '$e'),
        data: (prediction) {
          if (prediction == null) return const SizedBox.shrink();

          // The model either is not confident enough, or actively recognised
          // something it cannot diagnose. Both refuse rather than guess -- a
          // confident wrong diagnosis is the most dangerous output this app
          // can produce.
          if (prediction.shouldRouteToUncertain) {
            return UncertainBody(
              prediction: prediction,
              imagePath: imagePath,
            );
          }

          return _DiagnosisBody(prediction: prediction, imagePath: imagePath);
        },
      ),
    );
  }
}

class _DiagnosisBody extends StatelessWidget {
  const _DiagnosisBody({required this.prediction, required this.imagePath});

  final Prediction prediction;
  final String imagePath;

  @override
  Widget build(BuildContext context) {
    final label = prediction.top.label;
    final accent = AppColors.forCrop(label.crop);

    return ListView(
      padding: const EdgeInsets.all(AppSpace.screenPadding),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            File(imagePath),
            height: 220,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: AppSpace.cardGap),
        Text(
          label.bnName,
          style: AppType.display.copyWith(
            color: label.isHealthy ? AppColors.healthy : accent,
          ),
        ),
        const SizedBox(height: AppSpace.base),
        Text(label.name, style: AppType.caption),
        const SizedBox(height: AppSpace.cardGap),
        CertaintyBand(certainty: prediction.certainty),
        const SizedBox(height: AppSpace.cardGap),

        // "Likely" is shown, but the prompt to get a human opinion is made
        // prominent rather than buried.
        if (prediction.certainty.segments == 2) const _ConsultCard(),

        const _TreatmentPlaceholder(),

        if (kDebugMode) ...[
          const SizedBox(height: AppSpace.cardGap),
          Text(
            'inference ${prediction.latencyMs} ms',
            style: AppType.caption,
          ),
        ],
      ],
    );
  }
}

class _ConsultCard extends StatelessWidget {
  const _ConsultCard();

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(bottom: AppSpace.cardGap),
        padding: const EdgeInsets.all(AppSpace.cardPadding),
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.caution, width: 1.5),
        ),
        child: Text(
          'এই ফলাফল সম্পূর্ণ নিশ্চিত নয়। ব্যবস্থা নেওয়ার আগে একজন '
          'কৃষি কর্মকর্তার পরামর্শ নিন।',
          style: AppType.body,
        ),
      );
}

/// Treatment content is deliberately not written yet.
///
/// Every entry has to be sourced from a BRRI or DAE publication and cited in
/// `assets/content/diseases_bn.json`. Inventing a dosage for a farmer is the
/// one thing this app must never do, so the section ships empty until the
/// sources are in hand (TASKS.md M3).
class _TreatmentPlaceholder extends StatelessWidget {
  const _TreatmentPlaceholder();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(AppSpace.cardPadding),
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('চিকিৎসা', style: AppType.heading),
            const SizedBox(height: AppSpace.base * 2),
            Text(
              'চিকিৎসার তথ্য এখনো যোগ করা হয়নি। প্রতিটি পরামর্শ BRRI বা DAE-এর '
              'প্রকাশনা থেকে যাচাই করে যোগ করা হবে।',
              style: AppType.body.copyWith(color: AppColors.inkSoft),
            ),
          ],
        ),
      );
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(AppSpace.screenPadding),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('বিশ্লেষণ করা যায়নি', style: AppType.title),
            const SizedBox(height: AppSpace.cardGap),
            Text(message, style: AppType.caption, textAlign: TextAlign.center),
          ],
        ),
      );
}
