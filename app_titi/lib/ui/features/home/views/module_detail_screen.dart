import 'package:app_titi/domain/models/curriculum_models.dart';
import 'package:app_titi/ui/core/titi_theme.dart';
import 'package:app_titi/ui/features/home/widgets/flashcard_deck.dart';
import 'package:app_titi/ui/features/home/widgets/lesson_visual_card.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Interactive lesson view with visual diagram, flashcards, chalkboard, and quiz.
class ModuleDetailScreen extends StatefulWidget {
  /// Creates a [ModuleDetailScreen].
  const ModuleDetailScreen({
    super.key,
    required this.module,
    required this.isCompleted,
    required this.onMarkCompleted,
    this.onWrongQuestion,
    this.onCorrectQuestion,
  });

  /// Module content to display.
  final StudyModule module;

  /// Whether this module was already marked complete by the student.
  final bool isCompleted;

  /// Callback invoked when the student finishes or marks the module done.
  final Future<void> Function() onMarkCompleted;

  /// Optional callback when a student misses a practice question.
  final Future<void> Function(String questionId)? onWrongQuestion;

  /// Optional callback when a student answers correctly.
  final Future<void> Function(String questionId)? onCorrectQuestion;

  @override
  State<ModuleDetailScreen> createState() => _ModuleDetailScreenState();
}

class _ModuleDetailScreenState extends State<ModuleDetailScreen> {
  final Map<int, int> _chosenAnswers = {};
  late bool _completed = widget.isCompleted;
  late int _visibleBoardSteps = widget.module.workedSteps.length;

  @override
  Widget build(BuildContext context) {
    final m = widget.module;
    final subjectColor =
        m.subject == SubjectArea.matematicas ? TitiTheme.coral : TitiTheme.teal;
    final correctCount = _chosenAnswers.entries.where((e) {
      return m.questions[e.key].correctIndex == e.value;
    }).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(m.title),
        actions: [
          if (_completed)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Chip(
                avatar: Icon(Icons.check_circle, size: 18, color: TitiTheme.teal),
                label: Text('Completado'),
                backgroundColor: Color(0xFFE6F3F1),
                side: BorderSide.none,
              ),
            ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    label: Text(m.gradeLabel),
                    backgroundColor: subjectColor.withValues(alpha: 0.12),
                    side: BorderSide.none,
                    labelStyle: TextStyle(
                      color: subjectColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (m.isFreePreview)
                    const Chip(
                      label: Text('Lección gratuita de muestra'),
                      backgroundColor: TitiTheme.sand,
                      side: BorderSide.none,
                    ),
                ],
              ),
              const SizedBox(height: 12),
              LessonVisualCard(
                visualType: m.visualType,
                accentColor: subjectColor,
              ),
              const SizedBox(height: 14),
              // Analogy & Rule Card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.lightbulb_rounded, color: subjectColor),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              m.analogyTitle,
                              style: const TextStyle(
                                fontSize: 17.5,
                                fontWeight: FontWeight.w800,
                                color: TitiTheme.navy,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        m.analogyBody,
                        style: const TextStyle(
                          fontSize: 14.5,
                          height: 1.5,
                          color: TitiTheme.navy,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: TitiTheme.sand,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: TitiTheme.border),
                        ),
                        child: Text(
                          'Regla clave: ${m.keyRule}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                            color: TitiTheme.navy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              // Interactive Flip Flashcards
              FlashcardDeck(
                cards: m.flashcards,
                accentColor: subjectColor,
              ),
              const SizedBox(height: 20),
              // Chalkboard Worked Example
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: TitiTheme.chalkboard,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: TitiTheme.chalkboardBorder,
                    width: 4,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'PIZARRÓN PASO A PASO',
                          style: TextStyle(
                            color: Color(0xFFF4B183),
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.1,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _visibleBoardSteps = _visibleBoardSteps <
                                      m.workedSteps.length
                                  ? m.workedSteps.length
                                  : 1;
                            });
                          },
                          child: Text(
                            _visibleBoardSteps < m.workedSteps.length
                                ? 'Mostrar todos'
                                : 'Modo paso a paso',
                            style: const TextStyle(
                              color: Color(0xFFF4B183),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ...m.workedSteps.take(_visibleBoardSteps).map(
                          (step) => Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.06),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Paso ${step.stepNumber}: ${step.boardLine}',
                                  style: const TextStyle(
                                    fontFamily: 'monospace',
                                    color: Colors.white,
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  step.explanation,
                                  style: const TextStyle(
                                    color: Color(0xFFD3E1EC),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    if (_visibleBoardSteps < m.workedSteps.length)
                      Align(
                        alignment: Alignment.centerRight,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Color(0xFFF4B183)),
                          ),
                          onPressed: () {
                            setState(() => _visibleBoardSteps += 1);
                          },
                          icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                          label: Text(
                            'Siguiente paso (${_visibleBoardSteps + 1}/${m.workedSteps.length})',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Practica lo aprendido',
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      color: TitiTheme.navy,
                    ),
                  ),
                  if (_chosenAnswers.isNotEmpty)
                    Chip(
                      label: Text(
                        'Aciertos: $correctCount / ${m.questions.length}',
                      ),
                      backgroundColor: const Color(0xFFE6F3F1),
                      side: BorderSide.none,
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: TitiTheme.teal,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              ...List.generate(m.questions.length, (qIndex) {
                final q = m.questions[qIndex];
                final chosen = _chosenAnswers[qIndex];
                final answered = chosen != null;

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ejercicio ${qIndex + 1} de ${m.questions.length}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w800,
                            color: TitiTheme.coral,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          q.prompt,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: TitiTheme.navy,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...List.generate(q.options.length, (optIndex) {
                          final isSelected = chosen == optIndex;
                          final isRight = q.correctIndex == optIndex;
                          Color bg = TitiTheme.ivory;
                          Color border = TitiTheme.border;
                          if (answered) {
                            if (isRight) {
                              bg = const Color(0xFFE6F3F1);
                              border = TitiTheme.teal;
                            } else if (isSelected) {
                              bg = const Color(0xFFFDECEB);
                              border = TitiTheme.danger;
                            }
                          }
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: answered
                                  ? null
                                  : () {
                                      setState(() {
                                        _chosenAnswers[qIndex] = optIndex;
                                      });
                                      if (optIndex == q.correctIndex) {
                                        widget.onCorrectQuestion?.call(q.id);
                                      } else {
                                        widget.onWrongQuestion?.call(q.id);
                                      }
                                    },
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: bg,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: border, width: 1.4),
                                ),
                                child: Text(
                                  q.options[optIndex],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: TitiTheme.navy,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                        if (answered) ...[
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: TitiTheme.sand,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${chosen == q.correctIndex ? "¡Correcto! " : "Solución paso a paso: "}${q.stepByStepSolution}',
                              style: const TextStyle(
                                color: TitiTheme.navy,
                                fontSize: 13.5,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _completed
                    ? null
                    : () async {
                        await widget.onMarkCompleted();
                        if (!mounted) return;
                        setState(() => _completed = true);
                      },
                icon: Icon(
                  _completed ? Icons.check_circle_rounded : Icons.done_all_rounded,
                ),
                label: Text(
                  _completed
                      ? 'Módulo completado'
                      : 'Marcar módulo como completado',
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
