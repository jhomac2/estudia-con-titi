import 'package:app_titi/domain/models/curriculum_models.dart';
import 'package:app_titi/ui/core/titi_theme.dart';
import 'package:app_titi/ui/features/exam/view_models/exam_view_model.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Timed offline exam simulator with live countdown, score, and error review.
class ExamSimulatorScreen extends StatelessWidget {
  /// Creates an [ExamSimulatorScreen].
  const ExamSimulatorScreen({
    super.key,
    required this.viewModel,
    required this.hasFullAccess,
    required this.onGoToLicense,
  });

  /// Backing exam ViewModel.
  final ExamViewModel viewModel;

  /// Whether the user currently holds a valid active license.
  final bool hasFullAccess;

  /// Navigates to the License activation tab when access is locked.
  final VoidCallback onGoToLicense;

  @override
  Widget build(BuildContext context) {
    if (!hasFullAccess) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_outline_rounded,
                      size: 48,
                      color: TitiTheme.coral,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Simulador de Examen con Nota',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: TitiTheme.navy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Activa tu licencia TITI para entrenar con exámenes cronometrados de Matemáticas y Lenguaje y revisar tus errores paso a paso.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: TitiTheme.slate, height: 1.45),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      onPressed: onGoToLicense,
                      icon: const Icon(Icons.vpn_key_rounded),
                      label: const Text('Activar o renovar licencia'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: switch (viewModel.phase) {
              ExamPhase.setup => _SetupView(viewModel: viewModel),
              ExamPhase.inProgress => _InProgressView(viewModel: viewModel),
              ExamPhase.finished => _ResultsView(viewModel: viewModel),
            },
          ),
        );
      },
    );
  }
}

class _SetupView extends StatelessWidget {
  const _SetupView({required this.viewModel});

  final ExamViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Configura tu simulador offline',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: TitiTheme.navy,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Responde contrarreloj como en una prueba real del colegio o examen de ingreso y revisa las soluciones al final.',
                  style: TextStyle(color: TitiTheme.slate),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Materia:',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: TitiTheme.navy,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Mixto (Mate + Lenguaje)'),
                      selected: viewModel.selectedSubject == null,
                      onSelected: (_) => viewModel.setSubject(null),
                    ),
                    ChoiceChip(
                      label: const Text('Solo Matemáticas'),
                      selected: viewModel.selectedSubject == SubjectArea.matematicas,
                      onSelected: (_) =>
                          viewModel.setSubject(SubjectArea.matematicas),
                    ),
                    ChoiceChip(
                      label: const Text('Solo Lenguaje'),
                      selected: viewModel.selectedSubject == SubjectArea.lenguaje,
                      onSelected: (_) =>
                          viewModel.setSubject(SubjectArea.lenguaje),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Text(
                  'Nivel escolar:',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: TitiTheme.navy,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Todos (8.º a 3.º BGU)'),
                      selected: viewModel.selectedGradeBand == null,
                      onSelected: (_) => viewModel.setGradeBand(null),
                    ),
                    ChoiceChip(
                      label: const Text('8.º - 10.º EGB'),
                      selected:
                          viewModel.selectedGradeBand == GradeBand.basicaSuperior,
                      onSelected: (_) =>
                          viewModel.setGradeBand(GradeBand.basicaSuperior),
                    ),
                    ChoiceChip(
                      label: const Text('1.º - 3.º Bachillerato'),
                      selected:
                          viewModel.selectedGradeBand == GradeBand.bachillerato,
                      onSelected: (_) =>
                          viewModel.setGradeBand(GradeBand.bachillerato),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () => viewModel.startExam(),
                  icon: const Icon(Icons.timer_rounded),
                  label: const Text('Comenzar simulador'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InProgressView extends StatelessWidget {
  const _InProgressView({required this.viewModel});

  final ExamViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final questions = viewModel.questions;
    if (questions.isEmpty) {
      return Center(
        child: FilledButton(
          onPressed: viewModel.resetToSetup,
          child: const Text('Volver'),
        ),
      );
    }

    final idx = viewModel.currentIndex;
    final q = questions[idx];
    final selected = viewModel.selectedAnswers[idx];
    final minutes = (viewModel.remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (viewModel.remainingSeconds % 60).toString().padLeft(2, '0');

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Pregunta ${idx + 1} de ${questions.length}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
                color: TitiTheme.navy,
              ),
            ),
            Chip(
              avatar: const Icon(Icons.timer_outlined, size: 18, color: TitiTheme.coral),
              label: Text('$minutes:$secs'),
              backgroundColor: TitiTheme.sand,
              side: BorderSide.none,
              labelStyle: const TextStyle(
                fontFamily: 'monospace',
                fontWeight: FontWeight.w800,
                color: TitiTheme.navy,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  q.topicTitle,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: TitiTheme.teal,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  q.prompt,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: TitiTheme.navy,
                  ),
                ),
                const SizedBox(height: 16),
                ...List.generate(q.options.length, (optIdx) {
                  final isPicked = selected == optIdx;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => viewModel.selectOption(optIdx),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isPicked ? TitiTheme.navy : TitiTheme.ivory,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isPicked ? TitiTheme.navy : TitiTheme.border,
                          ),
                        ),
                        child: Text(
                          q.options[optIdx],
                          style: TextStyle(
                            color: isPicked ? Colors.white : TitiTheme.navy,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OutlinedButton(
              onPressed: idx > 0 ? () => viewModel.goToQuestion(idx - 1) : null,
              child: const Text('Anterior'),
            ),
            if (idx + 1 < questions.length)
              FilledButton(
                onPressed: () => viewModel.goToQuestion(idx + 1),
                child: const Text('Siguiente'),
              )
            else
              FilledButton.icon(
                onPressed: () => viewModel.finishExam(),
                icon: const Icon(Icons.flag_rounded),
                label: const Text('Finalizar y calificar'),
              ),
          ],
        ),
      ],
    );
  }
}

class _ResultsView extends StatelessWidget {
  const _ResultsView({required this.viewModel});

  final ExamViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final total = viewModel.questions.length;
    final correct = viewModel.correctCount;
    final pct = viewModel.scorePercentage;
    final grade10 = ((correct / (total == 0 ? 1 : total)) * 10).toStringAsFixed(1);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Resultado del Simulador',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: TitiTheme.navy,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 16,
                  runSpacing: 10,
                  children: [
                    _StatPill(label: 'Nota / 10', value: grade10),
                    _StatPill(label: 'Aciertos', value: '$correct / $total'),
                    _StatPill(label: 'Porcentaje', value: '$pct%'),
                  ],
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: viewModel.resetToSetup,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Hacer otro simulacro'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Revisión paso a paso',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: TitiTheme.navy,
          ),
        ),
        const SizedBox(height: 10),
        ...List.generate(viewModel.questions.length, (i) {
          final q = viewModel.questions[i];
          final chosen = viewModel.selectedAnswers[i];
          final isCorrect = chosen == q.correctIndex;
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        isCorrect
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                        color: isCorrect ? TitiTheme.teal : TitiTheme.danger,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${i + 1}. ${q.prompt}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: TitiTheme.navy,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tu respuesta: ${chosen != null ? q.options[chosen] : "Sin responder"} | Correcta: ${q.options[q.correctIndex]}',
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: TitiTheme.slate,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    q.stepByStepSolution,
                    style: const TextStyle(color: TitiTheme.navy, height: 1.4),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: TitiTheme.sand,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: TitiTheme.border),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: TitiTheme.navy,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: TitiTheme.slate),
          ),
        ],
      ),
    );
  }
}
