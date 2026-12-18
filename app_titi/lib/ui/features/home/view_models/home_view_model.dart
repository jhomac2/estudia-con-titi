import 'package:app_titi/data/repositories/curriculum_repository.dart';
import 'package:app_titi/data/repositories/progress_repository.dart';
import 'package:app_titi/data/services/app_update_service.dart';
import 'package:app_titi/domain/models/curriculum_models.dart';
import 'package:flutter/foundation.dart';

/// ViewModel for browsing progressive study modules, XP gamification, and update checks.
class HomeViewModel extends ChangeNotifier {
  /// Creates a [HomeViewModel].
  HomeViewModel({
    required CurriculumRepository curriculumRepository,
    required ProgressRepository progressRepository,
    AppUpdateService? updateService,
  })  : _curriculumRepository = curriculumRepository,
        _progressRepository = progressRepository,
        _updateService = updateService ?? AppUpdateService();

  final CurriculumRepository _curriculumRepository;
  final ProgressRepository _progressRepository;
  final AppUpdateService _updateService;

  GradeBand? _selectedGradeBand;
  Set<String> _completedModules = {};
  int _bestExamPct = 0;
  int _examsTaken = 0;
  int _xp = 0;
  int _streakDays = 0;
  int _arcadeBestScore = 0;
  int _errorHunterBestScore = 0;
  Set<String> _wrongQuestionIds = {};
  AppUpdateInfo? _availableUpdate;
  bool _checkingUpdate = false;

  /// Optional grade band filter (`null` shows all levels).
  GradeBand? get selectedGradeBand => _selectedGradeBand;

  /// Set of completed module IDs.
  Set<String> get completedModules => _completedModules;

  /// Best score percentage reached in the exam simulator.
  int get bestExamPct => _bestExamPct;

  /// Number of completed simulator exams.
  int get examsTaken => _examsTaken;

  /// Total XP earned offline.
  int get xp => _xp;

  /// Current student level starting at 1.
  int get level => (_xp ~/ 200) + 1;

  /// Progress toward next level (`0.0` to `1.0`).
  double get levelProgress => (_xp % 200) / 200.0;

  /// Student rank title based on XP.
  String get rankTitle => _progressRepository.getRankTitle();

  /// Consecutive study days streak.
  int get streakDays => _streakDays;

  /// Personal record in Lightning 60s mini-game.
  int get arcadeBestScore => _arcadeBestScore;

  /// Personal record in Error Hunter mini-game.
  int get errorHunterBestScore => _errorHunterBestScore;

  /// Newer release info when detected online.
  AppUpdateInfo? get availableUpdate => _availableUpdate;

  /// Whether an update check is currently running.
  bool get checkingUpdate => _checkingUpdate;

  /// Underlying update service for direct install/download actions.
  AppUpdateService get updateService => _updateService;

  /// Total curriculum modules available across both subjects.
  int get totalModulesCount => _curriculumRepository.getModules().length;

  /// Loads persisted local progress and gamification stats.
  void loadProgress() {
    _completedModules = _progressRepository.getCompletedModules();
    _bestExamPct = _progressRepository.getBestExamPercentage();
    _examsTaken = _progressRepository.getExamsTakenCount();
    _xp = _progressRepository.getXp();
    _streakDays = _progressRepository.getStreakDays();
    _arcadeBestScore = _progressRepository.getArcadeBestScore();
    _errorHunterBestScore = _progressRepository.getErrorHunterBestScore();
    _wrongQuestionIds = _progressRepository.getWrongQuestionIds();
    notifyListeners();
  }

  /// Checks GitHub Releases for a newer version silently.
  Future<AppUpdateInfo?> checkForUpdates() async {
    if (_checkingUpdate) return _availableUpdate;
    _checkingUpdate = true;
    notifyListeners();
    final info = await _updateService.checkForUpdate();
    _availableUpdate = info;
    _checkingUpdate = false;
    notifyListeners();
    return info;
  }

  /// Updates the active grade filter.
  void setGradeBand(GradeBand? band) {
    _selectedGradeBand = band;
    notifyListeners();
  }

  /// Returns filtered modules for [subject].
  List<StudyModule> modulesForSubject(SubjectArea subject) {
    return _curriculumRepository.getModules(
      subject: subject,
      gradeBand: _selectedGradeBand,
    );
  }

  /// Collects curriculum questions for mini-games.
  List<PracticeQuestion> allQuestions({bool onlyFreePreview = false}) {
    final result = <PracticeQuestion>[];
    for (final m in _curriculumRepository.getModules()) {
      if (onlyFreePreview && !m.isFreePreview) continue;
      result.addAll(m.questions);
    }
    return result;
  }

  /// Returns previously missed questions waiting for review.
  List<PracticeQuestion> wrongQuestionsForReview() {
    if (_wrongQuestionIds.isEmpty) return const [];
    return allQuestions()
        .where((q) => _wrongQuestionIds.contains(q.id))
        .toList();
  }

  /// Marks [moduleId] as completed and refreshes XP/streak.
  Future<void> markCompleted(String moduleId) async {
    _completedModules = await _progressRepository.markModuleCompleted(moduleId);
    loadProgress();
  }

  /// Records a missed question ID for later review.
  Future<void> recordWrongQuestion(String questionId) async {
    await _progressRepository.recordWrongQuestion(questionId);
    loadProgress();
  }

  /// Marks a previously missed question as mastered and grants bonus XP.
  Future<void> resolveWrongQuestion(String questionId) async {
    await _progressRepository.resolveWrongQuestion(questionId);
    await _progressRepository.addXp(15);
    loadProgress();
  }

  /// Records a Lightning Arcade game score.
  Future<bool> recordArcadeScore(int score) async {
    final isNewRecord = await _progressRepository.recordArcadeScore(score);
    loadProgress();
    return isNewRecord;
  }

  /// Records an Error Hunter mini-game score.
  Future<bool> recordErrorHunterScore(int score) async {
    final isNewRecord = await _progressRepository.recordErrorHunterScore(score);
    loadProgress();
    return isNewRecord;
  }
}
