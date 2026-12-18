import '../../domain/models/curriculum_models.dart';
import '../services/curriculum_seed.dart';

/// Repository exposing offline curriculum modules and exam question banks.
class CurriculumRepository {
  /// Returns all modules filtered by [subject] and optional [gradeBand].
  List<StudyModule> getModules({
    SubjectArea? subject,
    GradeBand? gradeBand,
  }) {
    return titiCurriculumSeed.where((module) {
      if (subject != null && module.subject != subject) return false;
      if (gradeBand != null && module.gradeBand != gradeBand) return false;
      return true;
    }).toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  /// Builds a balanced offline practice exam from the curriculum question bank.
  List<PracticeQuestion> buildExamQuestions({
    SubjectArea? subject,
    GradeBand? gradeBand,
    int maxQuestions = 10,
  }) {
    final pool = <PracticeQuestion>[];
    for (final module in getModules(subject: subject, gradeBand: gradeBand)) {
      pool.addAll(module.questions);
    }
    if (pool.length <= maxQuestions) {
      return pool;
    }
    return pool.take(maxQuestions).toList();
  }
}
