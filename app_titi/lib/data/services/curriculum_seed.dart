import '../../domain/models/curriculum_models.dart';
import 'language_curriculum_extra_seed.dart';
import 'language_curriculum_seed.dart';
import 'math_curriculum_extra_seed.dart';
import 'math_curriculum_seed.dart';

/// Complete offline progressive curriculum seed for TITI (36 modules, basic to pre-university).
final List<StudyModule> titiCurriculumSeed = List<StudyModule>.unmodifiable([
  ...titiMathCurriculum,
  ...titiMathExtraCurriculum,
  ...titiLanguageCurriculum,
  ...titiLanguageExtraCurriculum,
]);
