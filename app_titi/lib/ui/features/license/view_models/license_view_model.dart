import 'package:app_titi/data/repositories/license_repository.dart';
import 'package:app_titi/domain/models/license_models.dart';
import 'package:flutter/foundation.dart';

/// ViewModel managing offline license verification, device ID display, and activation.
class LicenseViewModel extends ChangeNotifier {
  /// Creates a [LicenseViewModel].
  LicenseViewModel({required LicenseRepository licenseRepository})
      : _licenseRepository = licenseRepository;

  final LicenseRepository _licenseRepository;

  LicenseStatus? _status;
  bool _isLoading = false;
  String? _feedbackMessage;
  bool _feedbackIsError = false;

  /// Latest verified license status.
  LicenseStatus? get status => _status;

  /// Whether an async license operation is currently running.
  bool get isLoading => _isLoading;

  /// Last feedback message after an activation attempt.
  String? get feedbackMessage => _feedbackMessage;

  /// Whether [feedbackMessage] represents an error.
  bool get feedbackIsError => _feedbackIsError;

  /// Whether full content is currently unlocked.
  bool get hasFullAccess => _status?.hasFullAccess ?? false;

  /// Current device identifier (`TITI-XXXX-XXXX`).
  String get deviceId => _status?.deviceId ?? 'Cargando...';

  /// Loads and verifies the stored license on startup or refresh.
  Future<void> loadLicense() async {
    _isLoading = true;
    notifyListeners();
    try {
      _status = await _licenseRepository.loadCurrentStatus();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Validates and activates a license [token] entered by the user.
  Future<bool> activateLicense(String token) async {
    _isLoading = true;
    _feedbackMessage = null;
    notifyListeners();
    try {
      final result = await _licenseRepository.activateToken(token);
      if (result.hasFullAccess) {
        _status = result;
        _feedbackMessage = result.message;
        _feedbackIsError = false;
        return true;
      } else {
        // Keep existing deviceId/status context while surfacing why activation failed.
        _status = await _licenseRepository.loadCurrentStatus();
        _feedbackMessage = result.message;
        _feedbackIsError = true;
        return false;
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Clears stored license token and refreshes status to free preview.
  Future<void> clearLicense() async {
    await _licenseRepository.clearLicense();
    _feedbackMessage = 'Licencia eliminada. Estás en modo vista previa.';
    _feedbackIsError = false;
    await loadLicense();
  }
}
