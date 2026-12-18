import 'package:app_titi/data/repositories/curriculum_repository.dart';
import 'package:app_titi/data/repositories/progress_repository.dart';
import 'package:app_titi/domain/models/curriculum_models.dart';
import 'package:flutter/foundation.dart';

/// ViewModel for browsing progressive study modules and tracking completion.
class HomeViewModel extends ChangeNotifier {
  /// Creates a [HomeViewModel].
  HomeViewModel({
    required CurriculumRepository curriculumRepository,
    required ProgressRepository progressRepository,
  })  : _curriculumRepository = curriculumRepository,
        _progressRepository = progressRepository;

  final CurriculumRepository _curriculumRepository;
  final ProgressRepository _progressRepository;

  GradeBand? _selectedGradeBand;
  Set<String> _completedModules = {};
  int _bestExamPct = 0;
  int _examsTaken = 0;

  /// Optional grade band filter (`null` shows all levels).
  GradeBand? get selectedGradeBand => _selectedGradeBand;

  /// Set of completed module IDs.
  Set<String> get completedModules => _completedModules;

  /// Best score percentage reached in the exam simulator.
  int get bestExamPct => _bestExamPct;

  /// Number of completed simulator exams.
  int get examsTaken => _examsTaken;

  /// Total curriculum modules available across both subjects.
  int get totalModulesCount => _curriculumRepository.getModules().length;

  /// Loads persisted local progress.
  void loadProgress() {
    _completedModules = _progressRepository.getCompletedModules();
    _bestExamPct = _progressRepository.getBestExamPercentage();
    _examsTaken = _progressRepository.getExamsTakenCount();
    notifyListeners();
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

  /// Marks [moduleId] as completed and updates listeners.
  Future<void> markCompleted(String moduleId) async {
    _completedModules = await _progressRepository.markModuleCompleted(moduleId);
    notifyListeners();
  }
}
