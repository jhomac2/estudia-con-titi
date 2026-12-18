import 'package:app_titi/data/repositories/curriculum_repository.dart';
import 'package:app_titi/data/repositories/license_repository.dart';
import 'package:app_titi/data/repositories/progress_repository.dart';
import 'package:app_titi/data/services/app_update_service.dart';
import 'package:app_titi/data/services/license_crypto_service.dart';
import 'package:app_titi/domain/models/curriculum_models.dart';
import 'package:app_titi/main.dart';
import 'package:app_titi/ui/features/exam/view_models/exam_view_model.dart';
import 'package:app_titi/ui/features/home/view_models/home_view_model.dart';
import 'package:app_titi/ui/features/license/view_models/license_view_model.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _testPublicKeyBase64 =
    'A6EHv/POEL4dcN0Y50vAmWfk1jCbpQ1fHdyGZBJVMbg=';

const String _validToken =
    'TITI1.eyJkIjoiVElUSS1URVNULTk5OTkiLCJlIjoiMjAyNy0wMS0xNyIsImkiOiIyMDI2LTEyLTE4IiwicCI6Ik1lbnN1YWwgMzAgZGlhcyIsInYiOjF9.oh7F74vHcR-dgciPhMfKd1H8KmVEM1MBVrPlRjO-SfRYa2vYTGpUIdckGcfhWmZmr8m28HPBMl4uCrbfyCtLAQ';

void main() {
  test('Curriculum includes 36 progressive modules and balanced exam bank', () {
    final repo = CurriculumRepository();
    final math = repo.getModules(subject: SubjectArea.matematicas);
    final lang = repo.getModules(subject: SubjectArea.lenguaje);

    expect(math.length, 18);
    expect(lang.length, 18);
    for (final module in [...math, ...lang]) {
      expect(module.flashcards.length, greaterThanOrEqualTo(3));
      expect(module.questions.length, greaterThanOrEqualTo(4));
    }

    final mixedExam = repo.buildExamQuestions(maxQuestions: 10);
    expect(mixedExam.length, 10);
    expect(mixedExam.any((q) => q.subject == SubjectArea.matematicas), isTrue);
    expect(mixedExam.any((q) => q.subject == SubjectArea.lenguaje), isTrue);
  });

  test('AppUpdateService compares semantic versions accurately', () {
    expect(AppUpdateService.isNewerVersion('v1.3.0', '1.2.0'), isTrue);
    expect(AppUpdateService.isNewerVersion('1.2.1', '1.2.0'), isTrue);
    expect(AppUpdateService.isNewerVersion('v1.2.0', '1.2.0'), isFalse);
    expect(AppUpdateService.isNewerVersion('v1.1.9', '1.2.0'), isFalse);
  });

  test('ProgressRepository tracks XP, streak, and wrong-question queue', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = ProgressRepository(prefs: prefs);

    await repo.markModuleCompleted('mat-01-signos');
    expect(repo.getXp(), 100);
    expect(repo.getStreakDays(), 1);

    await repo.recordWrongQuestion('mat-01-q1');
    expect(repo.getWrongQuestionIds(), contains('mat-01-q1'));
    await repo.resolveWrongQuestion('mat-01-q1');
    expect(repo.getWrongQuestionIds(), isNot(contains('mat-01-q1')));

    final isRec = await repo.recordArcadeScore(7);
    expect(isRec, isTrue);
    expect(repo.getArcadeBestScore(), 7);
  });

  testWidgets(
      'Free preview shows visual diagram, flip flashcards, Arcade tab, and license activation unlocks TITI',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final curriculumRepo = CurriculumRepository();
    final progressRepo = ProgressRepository(prefs: prefs);
    final licenseRepo = LicenseRepository(
      prefs: prefs,
      cryptoService: LicenseCryptoService(
        publicKeyBase64: _testPublicKeyBase64,
      ),
      clock: () => DateTime(2026, 12, 20),
      overrideDeviceId: 'TITI-TEST-9999',
    );

    final homeVm = HomeViewModel(
      curriculumRepository: curriculumRepo,
      progressRepository: progressRepo,
    )..loadProgress();
    final examVm = ExamViewModel(
      curriculumRepository: curriculumRepo,
      progressRepository: progressRepo,
    );
    final licenseVm = LicenseViewModel(licenseRepository: licenseRepo);
    await licenseVm.loadLicense();

    await tester.pumpWidget(
      TitiApp(
        homeViewModel: homeVm,
        examViewModel: examVm,
        licenseViewModel: licenseVm,
        autoCheckUpdates: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Ley de los Signos: Amigos y Enemigos'),
      250.0,
    );
    expect(find.text('Ley de los Signos: Amigos y Enemigos'), findsOneWidget);
    expect(find.text('Gratis'), findsOneWidget);

    await tester.tap(find.text('Ley de los Signos: Amigos y Enemigos'));
    await tester.pumpAndSettle();

    expect(find.text('ESQUEMA VISUAL'), findsOneWidget);
    expect(find.text('La regla de Amigos (+) y Enemigos (-)'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Flashcards rápidas'), 250.0);
    expect(find.text('¿Qué da (-) × (-)?'), findsOneWidget);
    await tester.tap(find.text('¿Qué da (-) × (-)?'));
    await tester.pumpAndSettle();
    expect(find.text('Positivo (+)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('PIZARRÓN PASO A PASO'),
      300.0,
    );
    expect(find.text('PIZARRÓN PASO A PASO'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('+20'), 300.0);
    await tester.tap(find.text('+20'));
    await tester.pumpAndSettle();
    expect(find.textContaining('¡Correcto!'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Arcade'));
    await tester.pumpAndSettle();
    expect(find.text('Relámpago 60s'), findsOneWidget);
    expect(find.text('Laboratorio de Gráficas'), findsOneWidget);

    await tester.tap(find.text('Licencia'));
    await tester.pumpAndSettle();

    expect(find.text('TITI-TEST-9999'), findsOneWidget);

    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), _validToken);
    await tester.ensureVisible(find.text('Activar TITI'));
    await tester.tap(find.text('Activar TITI'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Acceso completo activo'),
      -300.0,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Acceso completo activo'), findsOneWidget);
    expect(licenseVm.hasFullAccess, isTrue);
  });
}
