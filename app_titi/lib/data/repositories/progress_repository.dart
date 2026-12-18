import 'package:shared_preferences/shared_preferences.dart';

/// Persists offline module completion and best simulator exam scores locally.
class ProgressRepository {
  /// Creates a [ProgressRepository] backed by [SharedPreferences].
  ProgressRepository({required SharedPreferences prefs}) : _prefs = prefs;

  static const String _keyCompletedModules = 'titi_completed_modules_v1';
  static const String _keyBestExamPct = 'titi_best_exam_pct_v1';
  static const String _keyExamsTaken = 'titi_exams_taken_v1';

  final SharedPreferences _prefs;

  /// Returns the set of completed module IDs.
  Set<String> getCompletedModules() {
    final list = _prefs.getStringList(_keyCompletedModules) ?? const [];
    return list.toSet();
  }

  /// Marks [moduleId] as completed and persists locally.
  Future<Set<String>> markModuleCompleted(String moduleId) async {
    final current = getCompletedModules()..add(moduleId);
    await _prefs.setStringList(_keyCompletedModules, current.toList());
    return current;
  }

  /// Returns the highest exam percentage achieved (`0` to `100`).
  int getBestExamPercentage() => _prefs.getInt(_keyBestExamPct) ?? 0;

  /// Returns how many practice exams the student has finished.
  int getExamsTakenCount() => _prefs.getInt(_keyExamsTaken) ?? 0;

  /// Records a completed exam score percentage (`0` to `100`).
  Future<void> recordExamResult(int percentage) async {
    final taken = getExamsTakenCount() + 1;
    await _prefs.setInt(_keyExamsTaken, taken);
    if (percentage > getBestExamPercentage()) {
      await _prefs.setInt(_keyBestExamPct, percentage);
    }
  }
}
