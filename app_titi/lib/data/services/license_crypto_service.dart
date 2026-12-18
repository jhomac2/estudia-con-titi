import 'dart:convert';

import 'package:cryptography/cryptography.dart';

import '../../domain/models/license_models.dart';

/// Public Ed25519 key matching `admin_licencias/claves/titi_keys.json`.
///
/// Only the public key is embedded here so tokens can be verified offline
/// without exposing the private signing key.
const String titiPublicKeyBase64 =
    'XXxaJ4EGgv6ibix4/jrjI8JcybwhKJWknkG93FuoACQ=';

/// Verifies offline `TITI1.<payload>.<signature>` license tokens using Ed25519.
class LicenseCryptoService {
  /// Creates a [LicenseCryptoService] with an optional override public key.
  LicenseCryptoService({String? publicKeyBase64})
      : _publicKeyBytes = base64Decode(publicKeyBase64 ?? titiPublicKeyBase64);

  static const String tokenPrefix = 'TITI1';
  final List<int> _publicKeyBytes;
  final Ed25519 _ed25519 = Ed25519();

  /// Normalizes a device identifier and validates its format.
  static String normalizeDeviceId(String raw) {
    return raw.trim().toUpperCase();
  }

  /// Verifies [token] against [expectedDeviceId] and [referenceDate].
  ///
  /// When [clockTampered] is `true`, full access is denied regardless of date.
  Future<LicenseStatus> verifyToken({
    required String token,
    required String expectedDeviceId,
    required DateTime referenceDate,
    bool clockTampered = false,
  }) async {
    final normExpected = normalizeDeviceId(expectedDeviceId);
    final trimmed = token.trim();
    if (trimmed.isEmpty) {
      return LicenseStatus(
        state: LicenseState.unlicensed,
        deviceId: normExpected,
        message: 'Modo vista previa: activa una licencia para desbloquear todo.',
      );
    }

    final parts = trimmed.split('.');
    if (parts.length != 3 || parts[0] != tokenPrefix) {
      return LicenseStatus(
        state: LicenseState.invalid,
        deviceId: normExpected,
        message: 'Formato de licencia inválido. Verifica haber copiado todo el código.',
      );
    }

    late final List<int> payloadBytes;
    late final List<int> signatureBytes;
    late final Map<String, dynamic> rawMap;
    try {
      payloadBytes = _decodeBase64Url(parts[1]);
      signatureBytes = _decodeBase64Url(parts[2]);
      final decoded = jsonDecode(utf8.decode(payloadBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Payload is not a JSON object');
      }
      rawMap = decoded;
    } catch (_) {
      return LicenseStatus(
        state: LicenseState.invalid,
        deviceId: normExpected,
        message: 'No se pudo leer el código de licencia.',
      );
    }

    final publicKey = SimplePublicKey(
      _publicKeyBytes,
      type: KeyPairType.ed25519,
    );
    final isValidSig = await _ed25519.verify(
      payloadBytes,
      signature: Signature(signatureBytes, publicKey: publicKey),
    );
    if (!isValidSig) {
      return LicenseStatus(
        state: LicenseState.invalid,
        deviceId: normExpected,
        message: 'Firma digital inválida o licencia alterada.',
      );
    }

    final payload = _parsePayload(rawMap);
    if (payload == null) {
      return LicenseStatus(
        state: LicenseState.invalid,
        deviceId: normExpected,
        message: 'Datos de licencia incompletos.',
      );
    }

    if (normalizeDeviceId(payload.deviceId) != normExpected) {
      return LicenseStatus(
        state: LicenseState.invalid,
        deviceId: normExpected,
        payload: payload,
        message: 'Esta licencia pertenece a otro dispositivo (${payload.deviceId}).',
      );
    }

    if (clockTampered) {
      return LicenseStatus(
        state: LicenseState.clockTampered,
        deviceId: normExpected,
        payload: payload,
        message:
            'Se detectó un cambio manual de hora/fecha en el dispositivo. Restaura la fecha automática para continuar.',
      );
    }

    final today = DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
    );
    final expiry = DateTime(
      payload.expiryDate.year,
      payload.expiryDate.month,
      payload.expiryDate.day,
    );

    if (today.isAfter(expiry)) {
      return LicenseStatus(
        state: LicenseState.expired,
        deviceId: normExpected,
        payload: payload,
        message:
            'Tu licencia venció el ${_formatIsoDate(expiry)}. Renueva por WhatsApp para recuperar el acceso.',
      );
    }

    final daysLeft = expiry.difference(today).inDays;
    return LicenseStatus(
      state: LicenseState.active,
      deviceId: normExpected,
      payload: payload,
      daysRemaining: daysLeft,
      message:
          'Licencia activa (${payload.planLabel}) · Quedan $daysLeft días (vence ${_formatIsoDate(expiry)}).',
    );
  }

  LicensePayload? _parsePayload(Map<String, dynamic> map) {
    final device = map['d'];
    final expiryRaw = map['e'];
    final issuedRaw = map['i'];
    final plan = map['p'];
    final version = map['v'];
    if (device is! String || expiryRaw is! String || issuedRaw is! String) {
      return null;
    }
    final expiry = DateTime.tryParse(expiryRaw);
    final issued = DateTime.tryParse(issuedRaw);
    if (expiry == null || issued == null) {
      return null;
    }
    return LicensePayload(
      deviceId: device,
      expiryDate: expiry,
      issuedDate: issued,
      planLabel: plan is String && plan.isNotEmpty ? plan : 'Plan TITI',
      version: version is int ? version : 1,
    );
  }

  List<int> _decodeBase64Url(String input) {
    final normalized = base64Url.normalize(input.trim());
    return base64Url.decode(normalized);
  }

  String _formatIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
