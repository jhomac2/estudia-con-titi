// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/repositories/curriculum_repository.dart';
import 'data/repositories/license_repository.dart';
import 'data/repositories/progress_repository.dart';
import 'ui/core/titi_theme.dart';
import 'ui/features/exam/view_models/exam_view_model.dart';
import 'ui/features/home/view_models/home_view_model.dart';
import 'ui/features/home/views/home_screen.dart';
import 'ui/features/license/view_models/license_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  final curriculumRepository = CurriculumRepository();
  final licenseRepository = LicenseRepository(prefs: prefs);
  final progressRepository = ProgressRepository(prefs: prefs);

  final licenseViewModel = LicenseViewModel(licenseRepository: licenseRepository);
  final homeViewModel = HomeViewModel(
    curriculumRepository: curriculumRepository,
    progressRepository: progressRepository,
  );
  final examViewModel = ExamViewModel(
    curriculumRepository: curriculumRepository,
    progressRepository: progressRepository,
  );

  homeViewModel.loadProgress();
  await licenseViewModel.loadLicense();

  runApp(
    TitiApp(
      homeViewModel: homeViewModel,
      examViewModel: examViewModel,
      licenseViewModel: licenseViewModel,
    ),
  );
}

/// Root widget for the offline TITI study application.
class TitiApp extends StatelessWidget {
  /// Creates the root [TitiApp].
  const TitiApp({
    super.key,
    required this.homeViewModel,
    required this.examViewModel,
    required this.licenseViewModel,
    this.autoCheckUpdates = true,
  });

  final HomeViewModel homeViewModel;
  final ExamViewModel examViewModel;
  final LicenseViewModel licenseViewModel;
  final bool autoCheckUpdates;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TITI — Estudia con TITI',
      debugShowCheckedModeBanner: false,
      theme: TitiTheme.build(),
      home: HomeScreen(
        homeViewModel: homeViewModel,
        examViewModel: examViewModel,
        licenseViewModel: licenseViewModel,
        autoCheckUpdates: autoCheckUpdates,
      ),
    );
  }
}
