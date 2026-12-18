import 'package:shared_preferences/shared_preferences.dart';

/// Persists offline module completion, XP, streaks, arcade scores, and review errors.
class ProgressRepository {
  /// Creates a [ProgressRepository] backed by [SharedPreferences].
  ProgressRepository({required SharedPreferences prefs}) : _prefs = prefs;

  static const String _keyCompletedModules = 'titi_completed_modules_v1';
  static const String _keyBestExamPct = 'titi_best_exam_pct_v1';
  static const String _keyExamsTaken = 'titi_exams_taken_v1';
  static const String _keyXp = 'titi_xp_v2';
  static const String _keyStreakDays = 'titi_streak_days_v2';
  static const String _keyLastStudyDate = 'titi_last_study_date_v2';
  static const String _keyArcadeBest = 'titi_arcade_best_v2';
  static const String _keyErrorHunterBest = 'titi_error_hunter_best_v2';
  static const String _keyWrongQuestions = 'titi_wrong_questions_v2';

  final SharedPreferences _prefs;

  /// Returns the set of completed module IDs.
  Set<String> getCompletedModules() {
    final list = _prefs.getStringList(_keyCompletedModules) ?? const [];
    return list.toSet();
  }

  /// Marks [moduleId] as completed, awards XP once, and refreshes daily streak.
  Future<Set<String>> markModuleCompleted(String moduleId) async {
    final current = getCompletedModules();
    final isNew = current.add(moduleId);
    await _prefs.setStringList(_keyCompletedModules, current.toList());
    if (isNew) {
      await addXp(100);
    } else {
      await touchDailyStreak();
    }
    return current;
  }

  /// Returns the highest exam percentage achieved (`0` to `100`).
  int getBestExamPercentage() => _prefs.getInt(_keyBestExamPct) ?? 0;

  /// Returns how many practice exams the student has finished.
  int getExamsTakenCount() => _prefs.getInt(_keyExamsTaken) ?? 0;

  /// Total experience points earned offline.
  int getXp() => _prefs.getInt(_keyXp) ?? 0;

  /// Consecutive days the student has practiced.
  int getStreakDays() => _prefs.getInt(_keyStreakDays) ?? 0;

  /// Best score reached in the 60-second Lightning game.
  int getArcadeBestScore() => _prefs.getInt(_keyArcadeBest) ?? 0;

  /// Best score reached in the Error Hunter mini-game.
  int getErrorHunterBestScore() => _prefs.getInt(_keyErrorHunterBest) ?? 0;

  /// IDs of questions recently answered incorrectly for targeted review.
  Set<String> getWrongQuestionIds() {
    final list = _prefs.getStringList(_keyWrongQuestions) ?? const [];
    return list.toSet();
  }

  /// Records a completed exam score percentage (`0` to `100`), awards XP, and updates streak.
  Future<void> recordExamResult(
    int percentage, {
    int correctCount = 0,
  }) async {
    final taken = getExamsTakenCount() + 1;
    await _prefs.setInt(_keyExamsTaken, taken);
    if (percentage > getBestExamPercentage()) {
      await _prefs.setInt(_keyBestExamPct, percentage);
    }
    await addXp(40 + correctCount * 15);
  }

  /// Adds [amount] XP points and refreshes the daily study streak.
  Future<int> addXp(int amount) async {
    final next = getXp() + amount;
    await _prefs.setInt(_keyXp, next);
    await touchDailyStreak();
    return next;
  }

  /// Updates the consecutive-day study streak based on local calendar date.
  Future<int> touchDailyStreak({DateTime? now}) async {
    final today = _dateOnly(now ?? DateTime.now());
    final todayStr = _formatDate(today);
    final lastStr = _prefs.getString(_keyLastStudyDate);

    var streak = getStreakDays();
    if (lastStr == todayStr) {
      return streak == 0 ? 1 : streak;
    }

    if (lastStr != null) {
      final parsed = DateTime.tryParse(lastStr);
      if (parsed != null) {
        final diff = today.difference(_dateOnly(parsed)).inDays;
        streak = diff == 1 ? streak + 1 : 1;
      } else {
        streak = 1;
      }
    } else {
      streak = 1;
    }

    await _prefs.setInt(_keyStreakDays, streak);
    await _prefs.setString(_keyLastStudyDate, todayStr);
    return streak;
  }

  /// Records a Lightning Arcade score and persists any new personal record.
  Future<bool> recordArcadeScore(int score) async {
    await addXp(15 + score * 5);
    if (score > getArcadeBestScore()) {
      await _prefs.setInt(_keyArcadeBest, score);
      return true;
    }
    return false;
  }

  /// Records an Error Hunter mini-game score and persists any new record.
  Future<bool> recordErrorHunterScore(int score) async {
    await addXp(15 + score * 8);
    if (score > getErrorHunterBestScore()) {
      await _prefs.setInt(_keyErrorHunterBest, score);
      return true;
    }
    return false;
  }

  /// Adds [questionId] to the review-errors queue when missed.
  Future<void> recordWrongQuestion(String questionId) async {
    final current = getWrongQuestionIds()..add(questionId);
    await _prefs.setStringList(_keyWrongQuestions, current.toList());
  }

  /// Removes [questionId] from the review-errors queue once answered correctly.
  Future<void> resolveWrongQuestion(String questionId) async {
    final current = getWrongQuestionIds()..remove(questionId);
    await _prefs.setStringList(_keyWrongQuestions, current.toList());
  }

  /// Student rank label computed from total XP.
  String getRankTitle() {
    final xp = getXp();
    if (xp >= 2000) return 'Leyenda TITI';
    if (xp >= 1200) return 'Maestro TITI';
    if (xp >= 650) return 'Cracks del Aula';
    if (xp >= 250) return 'Explorador Pro';
    return 'Aprendiz TITI';
  }

  /// Current level starting at 1 (every 200 XP).
  int getLevel() => (getXp() ~/ 200) + 1;

  /// Progress ratio (`0.0` to `1.0`) toward the next level.
  double getLevelProgress() => (getXp() % 200) / 200.0;

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static String _formatDate(DateTime d) {
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }
}
