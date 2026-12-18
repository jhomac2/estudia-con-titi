import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/license_models.dart';
import '../services/license_crypto_service.dart';

/// Abstraction for retrieving the current wall-clock time (injectable for tests).
typedef ClockProvider = DateTime Function();

/// Manages device binding, offline Ed25519 license persistence, and clock-rollback protection.
class LicenseRepository {
  /// Creates a [LicenseRepository].
  LicenseRepository({
    required SharedPreferences prefs,
    LicenseCryptoService? cryptoService,
    ClockProvider? clock,
    String? overrideDeviceId,
  })  : _prefs = prefs,
        _cryptoService = cryptoService ?? LicenseCryptoService(),
        _clock = clock ?? DateTime.now,
        _overrideDeviceId = overrideDeviceId;

  static const String _keyDeviceId = 'titi_device_id_v1';
  static const String _keyLicenseToken = 'titi_license_token_v1';
  static const String _keyMaxSeenEpochMs = 'titi_max_seen_epoch_ms_v1';
  static const Duration _rollbackTolerance = Duration(hours: 2);

  final SharedPreferences _prefs;
  final LicenseCryptoService _cryptoService;
  final ClockProvider _clock;
  final String? _overrideDeviceId;

  /// Returns the stable `TITI-XXXX-XXXX` identifier for this device.
  Future<String> getOrCreateDeviceId() async {
    if (_overrideDeviceId != null && _overrideDeviceId.isNotEmpty) {
      return LicenseCryptoService.normalizeDeviceId(_overrideDeviceId);
    }

    final existing = _prefs.getString(_keyDeviceId);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }

    final generated = await _deriveDeviceId();
    await _prefs.setString(_keyDeviceId, generated);
    return generated;
  }

  /// Loads and verifies the currently stored license status.
  ///
  /// Also records a monotonic high-water timestamp to detect clock rollbacks
  /// and prevent bypassing an expiration date by turning the system clock back.
  Future<LicenseStatus> loadCurrentStatus() async {
    final deviceId = await getOrCreateDeviceId();
    final token = _prefs.getString(_keyLicenseToken) ?? '';

    final now = _clock();
    final nowMs = now.millisecondsSinceEpoch;
    final prevMaxMs = _prefs.getInt(_keyMaxSeenEpochMs);

    var clockTampered = false;
    DateTime effectiveDate = now;

    if (prevMaxMs != null) {
      if (nowMs < prevMaxMs - _rollbackTolerance.inMilliseconds) {
        clockTampered = true;
        effectiveDate = DateTime.fromMillisecondsSinceEpoch(prevMaxMs);
      } else if (nowMs > prevMaxMs) {
        await _prefs.setInt(_keyMaxSeenEpochMs, nowMs);
      }
    } else {
      await _prefs.setInt(_keyMaxSeenEpochMs, nowMs);
    }

    return _cryptoService.verifyToken(
      token: token,
      expectedDeviceId: deviceId,
      referenceDate: effectiveDate,
      clockTampered: clockTampered,
    );
  }

  /// Validates and persists a new license [token] entered by the student.
  ///
  /// Only stores the token when signature, device ID, and validity checks succeed.
  Future<LicenseStatus> activateToken(String token) async {
    final deviceId = await getOrCreateDeviceId();
    final now = _clock();
    final prevMaxMs = _prefs.getInt(_keyMaxSeenEpochMs);
    final clockTampered = prevMaxMs != null &&
        now.millisecondsSinceEpoch < prevMaxMs - _rollbackTolerance.inMilliseconds;

    final effectiveDate = (prevMaxMs != null && prevMaxMs > now.millisecondsSinceEpoch)
        ? DateTime.fromMillisecondsSinceEpoch(prevMaxMs)
        : now;

    final status = await _cryptoService.verifyToken(
      token: token,
      expectedDeviceId: deviceId,
      referenceDate: effectiveDate,
      clockTampered: clockTampered,
    );

    if (status.hasFullAccess) {
      await _prefs.setString(_keyLicenseToken, token.trim());
      if (prevMaxMs == null || now.millisecondsSinceEpoch > prevMaxMs) {
        await _prefs.setInt(_keyMaxSeenEpochMs, now.millisecondsSinceEpoch);
      }
    }
    return status;
  }

  /// Clears any stored license token (returning to free preview mode).
  Future<void> clearLicense() async {
    await _prefs.remove(_keyLicenseToken);
  }

  Future<String> _deriveDeviceId() async {
    String seedSource = '';
    if (Platform.isWindows) {
      seedSource = _readWindowsMachineGuid() ?? '';
    }
    if (seedSource.isEmpty) {
      final rand = Random.secure();
      final bytes = List<int>.generate(16, (_) => rand.nextInt(256));
      seedSource = '${Platform.operatingSystem}:${base64Encode(bytes)}';
    } else {
      seedSource = 'win:$seedSource';
    }

    final digest = await Sha256().hash(utf8.encode(seedSource));
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final chars = List<String>.generate(
      8,
      (i) => alphabet[digest.bytes[i] % alphabet.length],
    );
    return 'TITI-${chars.sublist(0, 4).join()}-${chars.sublist(4, 8).join()}';
  }

  String? _readWindowsMachineGuid() {
    try {
      final res = Process.runSync(
        'reg',
        [
          'query',
          r'HKLM\SOFTWARE\Microsoft\Cryptography',
          '/v',
          'MachineGuid',
        ],
      );
      if (res.exitCode != 0) return null;
      final out = res.stdout.toString();
      final match = RegExp(r'MachineGuid\s+REG_SZ\s+(\S+)').firstMatch(out);
      return match?.group(1);
    } catch (_) {
      return null;
    }
  }
}
