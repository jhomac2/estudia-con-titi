import 'package:app_titi/domain/models/curriculum_models.dart';
import 'package:app_titi/ui/core/titi_theme.dart';
import 'package:app_titi/ui/features/arcade/views/error_hunter_screen.dart';
import 'package:app_titi/ui/features/arcade/views/graph_lab_screen.dart';
import 'package:app_titi/ui/features/arcade/views/lightning_game_screen.dart';
import 'package:app_titi/ui/features/home/view_models/home_view_model.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Gamified hub showing XP, daily streak, unlocked badges, mini-games, and live graph lab.
class ArcadeHubScreen extends StatelessWidget {
  /// Creates an [ArcadeHubScreen].
  const ArcadeHubScreen({
    super.key,
    required this.homeViewModel,
    required this.hasFullAccess,
    required this.onGoToLicense,
  });

  /// Backing ViewModel holding curriculum & progress stats.
  final HomeViewModel homeViewModel;

  /// Whether paid games are unlocked.
  final bool hasFullAccess;

  /// Navigates to the License screen.
  final VoidCallback onGoToLicense;

  @override
  Widget build(BuildContext context) {
    final vm = homeViewModel;
    final pool = vm.allQuestions(onlyFreePreview: !hasFullAccess);
    final wrongPool = vm.wrongQuestionsForReview();

    final badges = <(String, IconData, bool)>[
      ('Primer Paso', Icons.flag_rounded, vm.completedModules.isNotEmpty),
      ('Racha 3d', Icons.local_fire_department_rounded, vm.streakDays >= 3),
      ('Rayo TITI', Icons.bolt_rounded, vm.arcadeBestScore >= 5),
      ('Detective', Icons.search_rounded, vm.errorHunterBestScore >= 4),
      ('Simulacro Pro', Icons.quiz_rounded, vm.bestExamPct >= 80),
      ('Nivel 5', Icons.emoji_events_rounded, vm.level >= 5),
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 880),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Hero XP Banner with Boy + Puppy Mascot
            Card(
              color: TitiTheme.sand,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Image.asset(
                        'assets/images/titi_trophy.jpg',
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nivel ${vm.level} · ${vm.rankTitle}',
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: TitiTheme.navy,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: vm.levelProgress,
                              minHeight: 8,
                              color: TitiTheme.coral,
                              backgroundColor: TitiTheme.surface,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 12,
                            runSpacing: 6,
                            children: [
                              Text(
                                '${vm.xp} XP',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: TitiTheme.navy,
                                ),
                              ),
                              Text(
                                'Racha: ${vm.streakDays} día${vm.streakDays == 1 ? '' : 's'}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: TitiTheme.coral,
                                ),
                              ),
                              Text(
                                'Récord Relámpago: ${vm.arcadeBestScore}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: TitiTheme.teal,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Jueguitos y Laboratorio',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: TitiTheme.navy,
              ),
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 620 ? 2 : 1;
                final items = [
                  _ArcadeCard(
                    icon: Icons.bolt_rounded,
                    accent: TitiTheme.coral,
                    badge: 'Gratis / Full',
                    title: 'Relámpago 60s',
                    subtitle: 'Responde rápido para activar Combos ×2 y ×3 y romper tu récord.',
                    meta: 'Récord: ${vm.arcadeBestScore} pts',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LightningGameScreen(
                            questionPool: pool,
                            bestScore: vm.arcadeBestScore,
                            onGameFinished: vm.recordArcadeScore,
                          ),
                        ),
                      );
                    },
                  ),
                  _ArcadeCard(
                    icon: Icons.search_rounded,
                    accent: TitiTheme.teal,
                    badge: hasFullAccess ? 'Desbloqueado' : 'Pro',
                    title: 'Cazador de Errores',
                    subtitle: 'Toca la línea exacta con el fallo en ecuaciones y oraciones.',
                    meta: 'Récord: ${vm.errorHunterBestScore} / 8',
                    onTap: () {
                      if (!hasFullAccess) {
                        onGoToLicense();
                        return;
                      }
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ErrorHunterScreen(
                            onFinished: vm.recordErrorHunterScore,
                          ),
                        ),
                      );
                    },
                  ),
                  _ArcadeCard(
                    icon: Icons.show_chart_rounded,
                    accent: TitiTheme.navy,
                    badge: 'Interactivo',
                    title: 'Laboratorio de Gráficas',
                    subtitle: 'Mueve sliders de rectas (y = mx + b) y parábolas en vivo.',
                    meta: 'Libre para practicar',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const GraphLabScreen(),
                        ),
                      );
                    },
                  ),
                  _ArcadeCard(
                    icon: Icons.replay_circle_filled_rounded,
                    accent: const Color(0xFFD98A2B),
                    badge: '${wrongPool.length} pend.',
                    title: 'Repasar Mis Errores',
                    subtitle: 'Vuelve a intentar solo las preguntas donde fallaste antes.',
                    meta: wrongPool.isEmpty
                        ? '¡Vas al día!'
                        : '${wrongPool.length} por dominar',
                    onTap: () {
                      if (wrongPool.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              '¡Genial! No tienes errores pendientes. Practica un simulacro o lección.',
                            ),
                          ),
                        );
                        return;
                      }
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => _ErrorReviewScreen(
                            questions: wrongPool,
                            onResolved: vm.resolveWrongQuestion,
                          ),
                        ),
                      );
                    },
                  ),
                ];

                if (cols == 1) {
                  return Column(
                    children: items
                        .map((w) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: w,
                            ))
                        .toList(),
                  );
                }

                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: items
                      .map((w) => SizedBox(
                            width: (constraints.maxWidth - 12) / 2,
                            child: w,
                          ))
                      .toList(),
                );
              },
            ),
            const SizedBox(height: 18),
            const Text(
              'Tus Medallas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: TitiTheme.navy,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: badges.map((b) {
                final unlocked = b.$3;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: unlocked ? TitiTheme.surface : TitiTheme.sand,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: unlocked ? TitiTheme.teal : TitiTheme.border,
                      width: unlocked ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        b.$2,
                        size: 18,
                        color: unlocked ? TitiTheme.coral : TitiTheme.slate,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        b.$1,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: unlocked ? TitiTheme.navy : TitiTheme.slate,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _ArcadeCard extends StatelessWidget {
  const _ArcadeCard({
    required this.icon,
    required this.accent,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.meta,
    required this.onTap,
  });

  final IconData icon;
  final Color accent;
  final String badge;
  final String title;
  final String subtitle;
  final String meta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: accent, size: 24),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: TitiTheme.sand,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: TitiTheme.navy,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: TitiTheme.navy,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: TitiTheme.slate,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                meta,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorReviewScreen extends StatefulWidget {
  const _ErrorReviewScreen({
    required this.questions,
    required this.onResolved,
  });

  final List<PracticeQuestion> questions;
  final Future<void> Function(String questionId) onResolved;

  @override
  State<_ErrorReviewScreen> createState() => _ErrorReviewScreenState();
}

class _ErrorReviewScreenState extends State<_ErrorReviewScreen> {
  final Map<String, int> _picks = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Repasar Mis Errores')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: widget.questions.map((q) {
              final chosen = _picks[q.id];
              final answered = chosen != null;
              return Card(
                margin: const EdgeInsets.only(bottom: 14),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        q.topicTitle,
                        style: const TextStyle(
                          fontSize: 12,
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
                      const SizedBox(height: 10),
                      ...List.generate(q.options.length, (i) {
                        Color bg = TitiTheme.ivory;
                        Color border = TitiTheme.border;
                        if (answered) {
                          if (i == q.correctIndex) {
                            bg = const Color(0xFFE6F3F1);
                            border = TitiTheme.teal;
                          } else if (i == chosen) {
                            bg = const Color(0xFFFDECEB);
                            border = TitiTheme.danger;
                          }
                        }
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(10),
                            onTap: answered
                                ? null
                                : () async {
                                    setState(() => _picks[q.id] = i);
                                    if (i == q.correctIndex) {
                                      await widget.onResolved(q.id);
                                    }
                                  },
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: bg,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: border),
                              ),
                              child: Text(q.options[i]),
                            ),
                          ),
                        );
                      }),
                      if (answered)
                        Text(
                          '${chosen == q.correctIndex ? "¡Corregido (+15 XP)! " : "Repasa: "}${q.stepByStepSolution}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: TitiTheme.navy,
                            height: 1.4,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
