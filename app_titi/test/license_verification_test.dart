import 'package:app_titi/data/repositories/license_repository.dart';
import 'package:app_titi/data/services/license_crypto_service.dart';
import 'package:app_titi/domain/models/license_models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _testPublicKeyBase64 =
    'A6EHv/POEL4dcN0Y50vAmWfk1jCbpQ1fHdyGZBJVMbg=';

const String _validPythonSignedToken =
    'TITI1.eyJkIjoiVElUSS1URVNULTk5OTkiLCJlIjoiMjAyNy0wMS0xNyIsImkiOiIyMDI2LTEyLTE4IiwicCI6Ik1lbnN1YWwgMzAgZGlhcyIsInYiOjF9.oh7F74vHcR-dgciPhMfKd1H8KmVEM1MBVrPlRjO-SfRYa2vYTGpUIdckGcfhWmZmr8m28HPBMl4uCrbfyCtLAQ';

void main() {
  group('LicenseCryptoService (Python <-> Dart Ed25519)', () {
    late LicenseCryptoService service;

    setUp(() {
      service = LicenseCryptoService(publicKeyBase64: _testPublicKeyBase64);
    });

    test('accepts valid Python-signed token before expiry', () async {
      final status = await service.verifyToken(
        token: _validPythonSignedToken,
        expectedDeviceId: 'titi-test-9999',
        referenceDate: DateTime(2026, 12, 20),
      );

      expect(status.state, LicenseState.active);
      expect(status.hasFullAccess, isTrue);
      expect(status.daysRemaining, 28);
      expect(status.payload?.planLabel, 'Mensual 30 dias');
    });

    test('rejects token bound to a different device ID', () async {
      final status = await service.verifyToken(
        token: _validPythonSignedToken,
        expectedDeviceId: 'TITI-OTRO-1111',
        referenceDate: DateTime(2026, 12, 20),
      );

      expect(status.state, LicenseState.invalid);
      expect(status.hasFullAccess, isFalse);
      expect(status.message, contains('otro dispositivo'));
    });

    test('rejects tampered token signature', () async {
      final tampered =
          '${_validPythonSignedToken.substring(0, _validPythonSignedToken.length - 4)}AAAA';
      final status = await service.verifyToken(
        token: tampered,
        expectedDeviceId: 'TITI-TEST-9999',
        referenceDate: DateTime(2026, 12, 20),
      );

      expect(status.state, LicenseState.invalid);
      expect(status.hasFullAccess, isFalse);
    });

    test('blocks access when expiry date has passed', () async {
      final status = await service.verifyToken(
        token: _validPythonSignedToken,
        expectedDeviceId: 'TITI-TEST-9999',
        referenceDate: DateTime(2027, 1, 18),
      );

      expect(status.state, LicenseState.expired);
      expect(status.hasFullAccess, isFalse);
    });
  });

  group('LicenseRepository persistence & anti-rollback', () {
    test('detects clock rollback and keeps expired license blocked', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var currentTime = DateTime(2026, 12, 20, 12, 0);

      final repo = LicenseRepository(
        prefs: prefs,
        cryptoService: LicenseCryptoService(
          publicKeyBase64: _testPublicKeyBase64,
        ),
        clock: () => currentTime,
        overrideDeviceId: 'TITI-TEST-9999',
      );

      final initial = await repo.loadCurrentStatus();
      expect(initial.state, LicenseState.unlicensed);

      final activated = await repo.activateToken(_validPythonSignedToken);
      expect(activated.hasFullAccess, isTrue);

      // Advance clock past expiration date (2027-01-17)
      currentTime = DateTime(2027, 1, 20, 12, 0);
      final expiredStatus = await repo.loadCurrentStatus();
      expect(expiredStatus.state, LicenseState.expired);
      expect(expiredStatus.hasFullAccess, isFalse);

      // Roll device clock backwards to try bypassing expiration
      currentTime = DateTime(2026, 12, 25, 12, 0);
      final tamperedStatus = await repo.loadCurrentStatus();
      expect(tamperedStatus.state, LicenseState.clockTampered);
      expect(tamperedStatus.hasFullAccess, isFalse);
    });
  });
}
