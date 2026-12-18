/// Activation state of the offline TITI license.
enum LicenseState {
  /// No license installed yet; only free preview lessons are accessible.
  unlicensed,

  /// Valid signature, matching device ID, and within expiration date.
  active,

  /// License reached or passed its expiration date.
  expired,

  /// System clock was moved backwards to bypass expiration.
  clockTampered,

  /// Stored or entered license failed verification or belongs to another device.
  invalid,
}

/// Decoded and verified license payload.
class LicensePayload {
  /// Creates a decoded license payload.
  const LicensePayload({
    required this.deviceId,
    required this.expiryDate,
    required this.issuedDate,
    required this.planLabel,
    required this.version,
  });

  /// Bound device identifier (e.g., `TITI-4F8A-9C21`).
  final String deviceId;

  /// Inclusive local calendar date when access expires.
  final DateTime expiryDate;

  /// Issue date recorded by the admin generator.
  final DateTime issuedDate;

  /// Human-readable plan description.
  final String planLabel;

  /// Schema version (`1`).
  final int version;
}

/// Result returned when verifying or loading a license.
class LicenseStatus {
  /// Creates a license verification status snapshot.
  const LicenseStatus({
    required this.state,
    required this.deviceId,
    required this.message,
    this.payload,
    this.daysRemaining = 0,
  });

  /// Current license state.
  final LicenseState state;

  /// Current device identifier shown for activation.
  final String deviceId;

  /// User-facing status description in Spanish.
  final String message;

  /// Decoded payload when token structure and signature are valid.
  final LicensePayload? payload;

  /// Remaining calendar days before expiration, or `0` if inactive.
  final int daysRemaining;

  /// Whether full paid modules and exam simulator are unlocked.
  bool get hasFullAccess => state == LicenseState.active;
}
