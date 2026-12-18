import 'package:app_titi/data/repositories/curriculum_repository.dart';
import 'package:app_titi/data/repositories/license_repository.dart';
import 'package:app_titi/data/repositories/progress_repository.dart';
import 'package:app_titi/data/services/license_crypto_service.dart';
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
  testWidgets('Free preview opens lesson and license activation unlocks TITI',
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
      ),
    );
    await tester.pumpAndSettle();

    // Free preview badge should be visible on the initial module.
    expect(find.text('Ley de los Signos: Amigos y Enemigos'), findsOneWidget);
    expect(find.text('Gratis'), findsOneWidget);

    // Open free preview lesson and verify analogy + chalkboard + practice quiz.
    await tester.tap(find.text('Ley de los Signos: Amigos y Enemigos'));
    await tester.pumpAndSettle();
    expect(find.text('La regla de Amigos (+) y Enemigos (-)'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('PIZARRÓN PASO A PASO'),
      300.0,
    );
    expect(find.text('PIZARRÓN PASO A PASO'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('+20'), 300.0);
    await tester.tap(find.text('+20'));
    await tester.pumpAndSettle();
    expect(find.textContaining('¡Correcto!'), findsOneWidget);

    // Return to home and navigate to Licencia tab.
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Licencia'));
    await tester.pumpAndSettle();

    expect(find.text('TITI-TEST-9999'), findsOneWidget);

    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), _validToken);
    await tester.ensureVisible(find.text('Activar TITI'));
    await tester.tap(find.text('Activar TITI'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Acceso completo activo'));
    await tester.pumpAndSettle();
    expect(find.text('Acceso completo activo'), findsOneWidget);
    expect(licenseVm.hasFullAccess, isTrue);
  });
}
