/// Subject areas available in TITI.
enum SubjectArea {
  matematicas,
  lenguaje,
}

/// Progressive academic level bands from 8.º EGB to 3.º BGU.
enum GradeBand {
  basicaSuperior,
  bachillerato,
}

/// Visual diagram theme rendered offline inside each study module.
enum LessonVisualType {
  signMatrix,
  numberLineDebt,
  pemdasPyramid,
  fractionPie,
  powerTree,
  balanceBridge,
  proportionBars,
  polynomialGroups,
  areaSquare,
  coordinateLines,
  triangleTrig,
  statsBars,
  mcmMcdGrid,
  scientificScale,
  inequalityLine,
  geometryShapes,
  logMirror,
  calculusSlope,
  guardBodyguard,
  segaBuilding,
  spellingShield,
  fourRoles,
  trafficComma,
  grammarBlocks,
  syntaxTrain,
  connectorSigns,
  readingPyramid,
  literaryPrism,
  essayPillars,
  apaCitation,
  syllableHiatus,
  wordRelations,
  verbTimeline,
  languageVices,
  textTypesGrid,
  literaryTimeline,
}

/// Interactive tap-to-flip flashcard summarizing a key rule or trap.
class FlashcardItem {
  /// Creates an immutable [FlashcardItem].
  const FlashcardItem({
    required this.frontTitle,
    required this.frontPrompt,
    required this.backAnswer,
    required this.example,
  });

  /// Short label on the front (e.g., "Trampa común" or "Regla rápida").
  final String frontTitle;

  /// Question or concept shown before flipping.
  final String frontPrompt;

  /// Concise answer revealed on tap.
  final String backAnswer;

  /// Short concrete example illustrating the rule.
  final String example;
}

/// A single step inside a worked example or chalkboard breakdown.
class WorkedStep {
  /// Creates an immutable worked step.
  const WorkedStep({
    required this.stepNumber,
    required this.boardLine,
    required this.explanation,
  });

  /// Step sequence number starting at 1.
  final int stepNumber;

  /// Short notation as written on the small whiteboard.
  final String boardLine;

  /// Plain-language explanation of this step.
  final String explanation;
}

/// Multiple-choice practice question with step-by-step feedback.
class PracticeQuestion {
  /// Creates an immutable practice question.
  const PracticeQuestion({
    required this.id,
    required this.subject,
    required this.gradeBand,
    required this.topicTitle,
    required this.prompt,
    required this.options,
    required this.correctIndex,
    required this.stepByStepSolution,
  });

  /// Unique identifier for progress tracking.
  final String id;

  /// Subject area this question belongs to.
  final SubjectArea subject;

  /// Target grade band.
  final GradeBand gradeBand;

  /// Topic label displayed during exam review.
  final String topicTitle;

  /// Question text shown to the student.
  final String prompt;

  /// Answer choices in display order.
  final List<String> options;

  /// Zero-based index of the correct choice in [options].
  final int correctIndex;

  /// Clear explanation shown after answering or during review.
  final String stepByStepSolution;
}

/// Complete offline study unit containing visual diagram, flashcards, board steps, and practice.
class StudyModule {
  /// Creates an immutable study module.
  const StudyModule({
    required this.id,
    required this.order,
    required this.subject,
    required this.gradeBand,
    required this.gradeLabel,
    required this.title,
    required this.subtitle,
    required this.analogyTitle,
    required this.analogyBody,
    required this.keyRule,
    required this.visualType,
    required this.flashcards,
    required this.workedSteps,
    required this.questions,
    this.isFreePreview = false,
  });

  /// Unique module identifier.
  final String id;

  /// Progressive order index inside the subject.
  final int order;

  /// Subject area.
  final SubjectArea subject;

  /// Target grade band.
  final GradeBand gradeBand;

  /// Human-readable grade range (e.g., "8.º EGB · Bases").
  final String gradeLabel;

  /// Module title.
  final String title;

  /// Short summary shown in the module card.
  final String subtitle;

  /// Title of the real-life analogy section.
  final String analogyTitle;

  /// Concise real-life analogy explanation in everyday language.
  final String analogyBody;

  /// Memorable takeaway rule.
  final String keyRule;

  /// Vector diagram type displayed at the top of the lesson.
  final LessonVisualType visualType;

  /// Interactive flip flashcards for quick visual review.
  final List<FlashcardItem> flashcards;

  /// Step-by-step worked example simulating the whiteboard.
  final List<WorkedStep> workedSteps;

  /// Interactive practice exercises for this module.
  final List<PracticeQuestion> questions;

  /// Whether this module is unlocked without a paid license.
  final bool isFreePreview;
}
