import 'dart:async';
import 'dart:math' as math;

import 'package:app_titi/domain/models/curriculum_models.dart';
import 'package:app_titi/ui/core/titi_theme.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Fast-paced 60-second Lightning trivia game with combos and XP rewards.
class LightningGameScreen extends StatefulWidget {
  /// Creates a [LightningGameScreen].
  const LightningGameScreen({
    super.key,
    required this.questionPool,
    required this.bestScore,
    required this.onGameFinished,
  });

  /// Pool of practice questions from the offline curriculum.
  final List<PracticeQuestion> questionPool;

  /// Current personal record score.
  final int bestScore;

  /// Persists the final score and returns `true` when it's a new record.
  final Future<bool> Function(int score) onGameFinished;

  @override
  State<LightningGameScreen> createState() => _LightningGameScreenState();
}

class _LightningGameScreenState extends State<LightningGameScreen> {
  static const int _durationSeconds = 60;
  final math.Random _rng = math.Random();

  late List<PracticeQuestion> _deck;
  int _index = 0;
  int _score = 0;
  int _streak = 0;
  int _secondsLeft = _durationSeconds;
  bool _running = false;
  bool _finished = false;
  bool _newRecord = false;
  bool? _lastWasCorrect;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _prepareDeck();
  }

  void _prepareDeck() {
    _deck = List<PracticeQuestion>.from(widget.questionPool)..shuffle(_rng);
  }

  void _start() {
    _timer?.cancel();
    _prepareDeck();
    setState(() {
      _index = 0;
      _score = 0;
      _streak = 0;
      _secondsLeft = _durationSeconds;
      _running = true;
      _finished = false;
      _newRecord = false;
      _lastWasCorrect = null;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_secondsLeft <= 1) {
        _finish();
      } else {
        setState(() => _secondsLeft -= 1);
      }
    });
  }

  Future<void> _finish() async {
    _timer?.cancel();
    _timer = null;
    if (_finished) return;
    setState(() {
      _running = false;
      _finished = true;
      _secondsLeft = 0;
    });
    final isRecord = await widget.onGameFinished(_score);
    if (!mounted) return;
    setState(() => _newRecord = isRecord);
  }

  void _answer(int optIndex) {
    if (!_running || _deck.isEmpty) return;
    final q = _deck[_index % _deck.length];
    final correct = optIndex == q.correctIndex;
    setState(() {
      _lastWasCorrect = correct;
      if (correct) {
        _streak += 1;
        final multiplier = _streak >= 5 ? 3 : (_streak >= 3 ? 2 : 1);
        _score += multiplier;
      } else {
        _streak = 0;
      }
      _index += 1;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final current = _deck.isNotEmpty ? _deck[_index % _deck.length] : null;
    final multiplier = _streak >= 5 ? 3 : (_streak >= 3 ? 2 : 1);

    return Scaffold(
      appBar: AppBar(title: const Text('Relámpago 60s')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: !_running && !_finished
                ? _buildIntro()
                : _finished
                    ? _buildSummary()
                    : _buildActiveGame(current!, multiplier),
          ),
        ),
      ),
    );
  }

  Widget _buildIntro() {
    return ListView(
      children: [
        Card(
          color: TitiTheme.sand,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    'assets/images/titi_trophy.jpg',
                    width: 170,
                    height: 170,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  '¡Reto Relámpago de 60 segundos!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: TitiTheme.navy,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Responde la mayor cantidad de preguntas de Matemáticas y Lenguaje antes de que se acabe el reloj. ¡3 aciertos seguidos activan Combo ×2 y 5 seguidos activan ×3!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: TitiTheme.slate, height: 1.45),
                ),
                const SizedBox(height: 16),
                Chip(
                  avatar: const Icon(Icons.emoji_events_rounded, size: 18, color: TitiTheme.coral),
                  label: Text('Récord actual: ${widget.bestScore} pts'),
                  backgroundColor: TitiTheme.surface,
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: widget.questionPool.isEmpty ? null : _start,
                  icon: const Icon(Icons.bolt_rounded),
                  label: const Text('¡Empezar partida!'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildActiveGame(PracticeQuestion q, int multiplier) {
    final color = _secondsLeft <= 10 ? TitiTheme.danger : TitiTheme.navy;

    return ListView(
      children: [
        Row(
          children: [
            _HudPill(
              icon: Icons.timer_rounded,
              label: '${_secondsLeft}s',
              color: color,
            ),
            const SizedBox(width: 8),
            _HudPill(
              icon: Icons.stars_rounded,
              label: '$_score pts',
              color: TitiTheme.teal,
            ),
            const SizedBox(width: 8),
            if (multiplier > 1)
              _HudPill(
                icon: Icons.local_fire_department_rounded,
                label: 'Combo ×$multiplier',
                color: TitiTheme.coral,
              ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: _secondsLeft / _durationSeconds,
            minHeight: 8,
            color: _secondsLeft <= 10 ? TitiTheme.danger : TitiTheme.coral,
            backgroundColor: TitiTheme.sand,
          ),
        ),
        if (_lastWasCorrect != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _lastWasCorrect!
                  ? const Color(0xFFE6F3F1)
                  : const Color(0xFFFDECEB),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              _lastWasCorrect!
                  ? '¡Bien hecho! Racha: $_streak'
                  : '¡Casi! Sigue intentando',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: _lastWasCorrect! ? TitiTheme.teal : TitiTheme.danger,
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  q.subject == SubjectArea.matematicas
                      ? 'Matemáticas · ${q.topicTitle}'
                      : 'Lenguaje · ${q.topicTitle}',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: q.subject == SubjectArea.matematicas
                        ? TitiTheme.coral
                        : TitiTheme.teal,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  q.prompt,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: TitiTheme.navy,
                  ),
                ),
                const SizedBox(height: 16),
                ...List.generate(q.options.length, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => _answer(i),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: TitiTheme.ivory,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: TitiTheme.border, width: 1.5),
                        ),
                        child: Text(
                          q.options[i],
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: TitiTheme.navy,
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
      ],
    );
  }

  Widget _buildSummary() {
    return ListView(
      children: [
        Card(
          color: TitiTheme.sand,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    'assets/images/titi_trophy.jpg',
                    width: 150,
                    height: 150,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  _newRecord ? '¡NUEVO RÉCORD!' : '¡Tiempo cumplido!',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: TitiTheme.navy,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$_score pts',
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w900,
                    color: TitiTheme.coral,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '+${15 + _score * 5} XP ganados para subir de nivel',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: TitiTheme.teal,
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    FilledButton.icon(
                      onPressed: _start,
                      icon: const Icon(Icons.replay_rounded),
                      label: const Text('Jugar de nuevo'),
                    ),
                    OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Volver al Arcade'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HudPill extends StatelessWidget {
  const _HudPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(fontWeight: FontWeight.w800, color: color),
          ),
        ],
      ),
    );
  }
}
