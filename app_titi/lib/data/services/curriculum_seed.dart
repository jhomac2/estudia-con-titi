import '../../domain/models/curriculum_models.dart';
import 'language_curriculum_seed.dart';
import 'math_curriculum_seed.dart';

/// Complete offline progressive curriculum seed for TITI (24 modules, 8.º EGB to 3.º BGU).
final List<StudyModule> titiCurriculumSeed = List<StudyModule>.unmodifiable([
  ...titiMathCurriculum,
  ...titiLanguageCurriculum,
]);
