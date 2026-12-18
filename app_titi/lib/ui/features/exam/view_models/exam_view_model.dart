import 'dart:async';

import 'package:app_titi/data/repositories/curriculum_repository.dart';
import 'package:app_titi/data/repositories/progress_repository.dart';
import 'package:app_titi/domain/models/curriculum_models.dart';
import 'package:flutter/foundation.dart';

/// Lifecycle phase of the offline exam simulator.
enum ExamPhase {
  setup,
  inProgress,
  finished,
}

/// ViewModel powering the timed offline exam simulator.
class ExamViewModel extends ChangeNotifier {
  /// Creates an [ExamViewModel].
  ExamViewModel({
    required CurriculumRepository curriculumRepository,
    required ProgressRepository progressRepository,
  })  : _curriculumRepository = curriculumRepository,
        _progressRepository = progressRepository;

  final CurriculumRepository _curriculumRepository;
  final ProgressRepository _progressRepository;

  ExamPhase _phase = ExamPhase.setup;
  SubjectArea? _selectedSubject;
  GradeBand? _selectedGradeBand;
  List<PracticeQuestion> _questions = const [];
  final Map<int, int> _selectedAnswers = {};
  int _currentIndex = 0;
  int _remainingSeconds = 0;
  Timer? _timer;

  /// Current simulator phase.
  ExamPhase get phase => _phase;

  /// Selected subject filter (`null` = mixed Matemáticas + Lenguaje).
  SubjectArea? get selectedSubject => _selectedSubject;

  /// Selected grade filter (`null` = all levels).
  GradeBand? get selectedGradeBand => _selectedGradeBand;

  /// Questions in the current exam session.
  List<PracticeQuestion> get questions => _questions;

  /// Map from question index to selected option index.
  Map<int, int> get selectedAnswers => Map.unmodifiable(_selectedAnswers);

  /// Active question index while [phase] is [ExamPhase.inProgress].
  int get currentIndex => _currentIndex;

  /// Remaining seconds on the countdown timer.
  int get remainingSeconds => _remainingSeconds;

  /// Updates the subject filter on the setup screen.
  void setSubject(SubjectArea? subject) {
    _selectedSubject = subject;
    notifyListeners();
  }

  /// Updates the grade band filter on the setup screen.
  void setGradeBand(GradeBand? band) {
    _selectedGradeBand = band;
    notifyListeners();
  }

  /// Starts a timed exam session (60 seconds per question).
  void startExam({int maxQuestions = 8}) {
    _timer?.cancel();
    _questions = _curriculumRepository.buildExamQuestions(
      subject: _selectedSubject,
      gradeBand: _selectedGradeBand,
      maxQuestions: maxQuestions,
    );
    _selectedAnswers.clear();
    _currentIndex = 0;
    _remainingSeconds = _questions.length * 60;
    _phase = ExamPhase.inProgress;
    notifyListeners();

    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds <= 1) {
        _remainingSeconds = 0;
        unawaited(finishExam());
      } else {
        _remainingSeconds -= 1;
        notifyListeners();
      }
    });
  }

  /// Records the student's chosen [optionIndex] for the current question.
  void selectOption(int optionIndex) {
    if (_phase != ExamPhase.inProgress) return;
    _selectedAnswers[_currentIndex] = optionIndex;
    notifyListeners();
  }

  /// Moves to a specific question index.
  void goToQuestion(int index) {
    if (index < 0 || index >= _questions.length) return;
    _currentIndex = index;
    notifyListeners();
  }

  /// Ends the exam, stops the timer, persists the score, and saves missed questions.
  Future<void> finishExam() async {
    _timer?.cancel();
    _timer = null;
    if (_phase == ExamPhase.finished) return;
    _phase = ExamPhase.finished;
    for (var i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      if (_selectedAnswers[i] == q.correctIndex) {
        await _progressRepository.resolveWrongQuestion(q.id);
      } else {
        await _progressRepository.recordWrongQuestion(q.id);
      }
    }
    await _progressRepository.recordExamResult(
      scorePercentage,
      correctCount: correctCount,
    );
    notifyListeners();
  }

  /// Resets back to the configuration screen.
  void resetToSetup() {
    _timer?.cancel();
    _timer = null;
    _phase = ExamPhase.setup;
    _selectedAnswers.clear();
    _currentIndex = 0;
    notifyListeners();
  }

  /// Number of correctly answered questions.
  int get correctCount {
    var count = 0;
    for (var i = 0; i < _questions.length; i++) {
      if (_selectedAnswers[i] == _questions[i].correctIndex) {
        count += 1;
      }
    }
    return count;
  }

  /// Integer score percentage (`0` to `100`).
  int get scorePercentage {
    if (_questions.isEmpty) return 0;
    return ((correctCount / _questions.length) * 100).round();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
