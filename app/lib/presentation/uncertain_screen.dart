import 'dart:io';

import 'package:flutter/material.dart';

import '../domain/entities/prediction.dart';
import 'theme/colors.dart';
import 'theme/typography.dart';
import 'widgets/certainty_band.dart';

/// Shown instead of a diagnosis whenever the app refuses to guess.
///
/// Three different situations land here and they are NOT the same thing:
///
///  * `not_a_leaf`   -- there is no leaf in the photo. Point at a leaf.
///  * `other_plant`  -- that is a plant, but a crop the model was never
///                      trained on. Nothing the user does will fix it.
///  * low confidence -- it may be a supported crop, but the photo is not good
///                      enough. Retaking it can help.
///
/// Collapsing them into one message would lose the difference between "point
/// at a leaf" and "this crop is not supported yet", which lead to completely
/// different user actions.
class UncertainBody extends StatelessWidget {
  const UncertainBody({
    super.key,
    required this.prediction,
    required this.imagePath,
  });

  final Prediction prediction;
  final String imagePath;

  _Reason get _reason {
    final label = prediction.top.label;
    if (label.isNotALeaf) return _Reason.notALeaf;
    if (label.isOtherPlant) return _Reason.unsupportedCrop;
    return _Reason.lowConfidence;
  }

  @override
  Widget build(BuildContext context) {
    final reason = _reason;

    return ListView(
      padding: const EdgeInsets.all(AppSpace.screenPadding),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.file(
            File(imagePath),
            height: 180,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: AppSpace.cardGap),
        Text(reason.headingBn, style: AppType.title),
        const SizedBox(height: AppSpace.base * 2),
        Text(
          reason.explanationBn,
          style: AppType.bodyLg.copyWith(color: AppColors.inkSoft),
        ),
        const SizedBox(height: AppSpace.cardGap),
        CertaintyBand(certainty: prediction.certainty),
        const SizedBox(height: AppSpace.cardGap * 1.5),
        if (reason.tipsBn.isNotEmpty) ...[
          Text('আবার তোলার সময়', style: AppType.heading),
          const SizedBox(height: AppSpace.base * 2),
          for (final tip in reason.tipsBn)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.base * 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('•  ', style: AppType.bodyLg),
                  Expanded(child: Text(tip, style: AppType.bodyLg)),
                ],
              ),
            ),
        ],
        const SizedBox(height: AppSpace.cardGap),
        SizedBox(
          height: AppSpace.touchTarget,
          child: FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.action),
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'আবার ছবি তুলুন',
              style: AppType.label.copyWith(color: AppColors.surface),
            ),
          ),
        ),
      ],
    );
  }
}

enum _Reason {
  notALeaf(
    headingBn: 'এটি পাতা নয়',
    explanationBn: 'ছবিতে কোনো পাতা খুঁজে পাওয়া যায়নি।',
    tipsBn: [
      'ক্যামেরা সরাসরি একটি পাতার দিকে ধরুন',
      'পাতাটি যেন ফ্রেমের বেশিরভাগ জায়গা নেয়',
    ],
  ),
  unsupportedCrop(
    headingBn: 'এই ফসল এখনো শেখানো হয়নি',
    explanationBn: 'এটি একটি গাছের পাতা, তবে এই অ্যাপ এখন শুধু ধান, আলু, '
        'টমেটো ও ভুট্টা চিনতে পারে।',
    // Retaking the photo cannot help here, so no tips are offered.
    tipsBn: [],
  ),
  lowConfidence(
    headingBn: 'নিশ্চিতভাবে বলা যাচ্ছে না',
    explanationBn: 'ছবিটি থেকে রোগ নিশ্চিত করা যায়নি। ভুল রোগ বলার চেয়ে '
        'চুপ থাকা নিরাপদ।',
    tipsBn: [
      'ভালো আলোতে তুলুন, তবে সরাসরি রোদের ঝলক এড়ান',
      'ক্যামেরা স্থির রাখুন — ঝাপসা ছবি চেনা কঠিন',
      'একটি পাতা ফ্রেমে ভরে তুলুন',
      'পাতার যে অংশে দাগ, সেটি স্পষ্ট দেখা যাচ্ছে কিনা দেখুন',
    ],
  );

  const _Reason({
    required this.headingBn,
    required this.explanationBn,
    required this.tipsBn,
  });

  final String headingBn;
  final String explanationBn;
  final List<String> tipsBn;
}
