import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'presentation/camera_screen.dart';
import 'presentation/theme/colors.dart';
import 'presentation/theme/typography.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: CropDoctorApp()));
}

class CropDoctorApp extends StatelessWidget {
  const CropDoctorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ফসল ডাক্তার',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.surface,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.action,
          primary: AppColors.action,
          surface: AppColors.surface,
        ),
        fontFamily: AppType.bodyFamily,
      ),
      home: const CameraScreen(),
    );
  }
}
