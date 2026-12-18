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

  /// Builds a balanced offline practice exam spreading questions across modules.
  List<PracticeQuestion> buildExamQuestions({
    SubjectArea? subject,
    GradeBand? gradeBand,
    int maxQuestions = 10,
  }) {
    final modules = getModules(subject: subject, gradeBand: gradeBand);
    final mathQueues = modules
        .where((m) => m.subject == SubjectArea.matematicas && m.questions.isNotEmpty)
        .map((m) => List<PracticeQuestion>.from(m.questions))
        .toList();
    final langQueues = modules
        .where((m) => m.subject == SubjectArea.lenguaje && m.questions.isNotEmpty)
        .map((m) => List<PracticeQuestion>.from(m.questions))
        .toList();

    final interleavedQueues = <List<PracticeQuestion>>[];
    final maxLen = mathQueues.length > langQueues.length
        ? mathQueues.length
        : langQueues.length;
    for (var i = 0; i < maxLen; i++) {
      if (i < mathQueues.length) interleavedQueues.add(mathQueues[i]);
      if (i < langQueues.length) interleavedQueues.add(langQueues[i]);
    }

    final result = <PracticeQuestion>[];
    var added = true;
    while (added && result.length < maxQuestions) {
      added = false;
      for (final queue in interleavedQueues) {
        if (queue.isNotEmpty && result.length < maxQuestions) {
          result.add(queue.removeAt(0));
          added = true;
        }
      }
    }
    return result;
  }
}
