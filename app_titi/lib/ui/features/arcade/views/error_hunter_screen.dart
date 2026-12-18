import 'package:app_titi/ui/core/titi_theme.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class _ErrorChallenge {
  const _ErrorChallenge({
    required this.subject,
    required this.title,
    required this.lines,
    required this.wrongLineIndex,
    required this.explanation,
  });

  final String subject;
  final String title;
  final List<String> lines;
  final int wrongLineIndex;
  final String explanation;
}

const List<_ErrorChallenge> _challenges = [
  _ErrorChallenge(
    subject: 'Matemáticas',
    title: '¿Dónde falló el despeje?',
    lines: [
      '2x + 6 = 14',
      '2x = 14 + 6',
      '2x = 20',
      'x = 10',
    ],
    wrongLineIndex: 1,
    explanation: 'El +6 cruza el signo igual RESTANDO (14 - 6 = 8), no sumando. La respuesta correcta era x = 4.',
  ),
  _ErrorChallenge(
    subject: 'Lenguaje',
    title: 'Toca la oración con error de tilde',
    lines: [
      'El cuaderno azul es nuevo.',
      'Tú estudiaste muy bien ayer.',
      'Me dijo que tu no vendrías.',
      'Él ganó el primer premio.',
    ],
    wrongLineIndex: 2,
    explanation: 'En "tú no vendrías" reemplaza a una persona, por eso "tú" SÍ lleva tilde diacrítica.',
  ),
  _ErrorChallenge(
    subject: 'Matemáticas',
    title: 'Encuentra la trampa de signos',
    lines: [
      '(-3) × (-4) = +12',
      '-5 - 2 = +7',
      '(+18) ÷ (-6) = -3',
      '(-2)³ = -8',
    ],
    wrongLineIndex: 1,
    explanation: 'En -5 - 2 NO hay multiplicación: debes 5 y debes 2 → en total debes 7 (-7).',
  ),
  _ErrorChallenge(
    subject: 'Lenguaje',
    title: 'Detecta el dequeísmo',
    lines: [
      'Estoy seguro de que aprobarás.',
      'Me alegro de que estés aquí.',
      'Pienso de que mañana lloverá.',
      'Se olvidó de que tenía clase.',
    ],
    wrongLineIndex: 2,
    explanation: 'Prueba con "ESO": dices "Pienso ESO" (no "de eso") → correcto: "Pienso que mañana lloverá".',
  ),
  _ErrorChallenge(
    subject: 'Matemáticas',
    title: 'Encuentra el paso mal hecho (PEMDAS)',
    lines: [
      '3 + 4 × 2',
      '= 7 × 2',
      '= 14',
    ],
    wrongLineIndex: 1,
    explanation: 'La multiplicación va ANTES que la suma: primero 4 × 2 = 8, luego 3 + 8 = 11.',
  ),
  _ErrorChallenge(
    subject: 'Lenguaje',
    title: 'Toca la oración con error de "haber"',
    lines: [
      'Hubo muchos estudiantes hoy.',
      'Había tres libros en la mesa.',
      'Hubieron varios problemas ayer.',
      'Ha habido mucha lluvia.',
    ],
    wrongLineIndex: 2,
    explanation: 'Cuando "haber" expresa existencia siempre va en singular: "Hubo varios problemas ayer".',
  ),
  _ErrorChallenge(
    subject: 'Matemáticas',
    title: '¿Qué paso de la inecuación falló?',
    lines: [
      '-2x > 8',
      'x > 8 ÷ (-2)',
      'x > -4',
    ],
    wrongLineIndex: 2,
    explanation: 'Al dividir ambos lados por un número negativo (-2), se INVIERTE el signo: x < -4.',
  ),
  _ErrorChallenge(
    subject: 'Lenguaje',
    title: 'Detecta la coma prohibida',
    lines: [
      'Profe, ya terminé mi tarea.',
      'El perro blanco, corrió rápido.',
      'TITI, nuestra app, funciona offline.',
      'Si estudias, mejorarás tus notas.',
    ],
    wrongLineIndex: 1,
    explanation: 'Nunca se pone coma entre el sujeto ("El perro blanco") y el verbo ("corrió").',
  ),
];

/// Interactive "Error Hunter" game where students tap the faulty line or sentence.
class ErrorHunterScreen extends StatefulWidget {
  /// Creates an [ErrorHunterScreen].
  const ErrorHunterScreen({
    super.key,
    required this.onFinished,
  });

  /// Callback returning whether a new personal record was set.
  final Future<bool> Function(int score) onFinished;

  @override
  State<ErrorHunterScreen> createState() => _ErrorHunterScreenState();
}

class _ErrorHunterScreenState extends State<ErrorHunterScreen> {
  int _index = 0;
  int _score = 0;
  int? _picked;
  bool _finished = false;
  bool _newRecord = false;

  void _pick(int lineIdx) {
    if (_picked != null) return;
    final c = _challenges[_index];
    setState(() {
      _picked = lineIdx;
      if (lineIdx == c.wrongLineIndex) _score += 1;
    });
  }

  Future<void> _next() async {
    if (_index + 1 >= _challenges.length) {
      final isRec = await widget.onFinished(_score);
      if (!mounted) return;
      setState(() {
        _finished = true;
        _newRecord = isRec;
      });
      return;
    }
    setState(() {
      _index += 1;
      _picked = null;
    });
  }

  void _restart() {
    setState(() {
      _index = 0;
      _score = 0;
      _picked = null;
      _finished = false;
      _newRecord = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cazador de Errores')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: _finished ? _buildDone() : _buildChallenge(),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildChallenge() {
    final c = _challenges[_index];
    final answered = _picked != null;
    final won = _picked == c.wrongLineIndex;

    return [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Caso ${_index + 1} de ${_challenges.length}',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: TitiTheme.slate,
            ),
          ),
          Chip(
            label: Text('Aciertos: $_score'),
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
      Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                c.subject,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: c.subject == 'Matemáticas'
                      ? TitiTheme.coral
                      : TitiTheme.teal,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                c.title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: TitiTheme.navy,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Toca la línea exacta que contiene el error:',
                style: TextStyle(color: TitiTheme.slate, fontSize: 13.5),
              ),
              const SizedBox(height: 16),
              ...List.generate(c.lines.length, (i) {
                Color bg = TitiTheme.ivory;
                Color border = TitiTheme.border;
                if (answered) {
                  if (i == c.wrongLineIndex) {
                    bg = const Color(0xFFE6F3F1);
                    border = TitiTheme.teal;
                  } else if (i == _picked) {
                    bg = const Color(0xFFFDECEB);
                    border = TitiTheme.danger;
                  }
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _pick(i),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: border, width: 1.5),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 13,
                            backgroundColor: TitiTheme.sand,
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: TitiTheme.navy,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              c.lines[i],
                              style: TextStyle(
                                fontFamily:
                                    c.subject == 'Matemáticas' ? 'monospace' : null,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: TitiTheme.navy,
                              ),
                            ),
                          ),
                          if (answered && i == c.wrongLineIndex)
                            const Icon(
                              Icons.search_rounded,
                              color: TitiTheme.teal,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              if (answered) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: TitiTheme.sand,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${won ? "¡Ojo de águila! " : "El error estaba en la línea ${c.wrongLineIndex + 1}: "}${c.explanation}',
                    style: const TextStyle(
                      color: TitiTheme.navy,
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: _next,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(
                      _index + 1 >= _challenges.length
                          ? 'Ver resultado'
                          : 'Siguiente caso',
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _buildDone() {
    return [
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
              const SizedBox(height: 14),
              Text(
                _newRecord ? '¡Nuevo récord de detective!' : '¡Casos resueltos!',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: TitiTheme.navy,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$_score / ${_challenges.length}',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                  color: TitiTheme.teal,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '+${15 + _score * 8} XP ganados',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: TitiTheme.coral,
                ),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 12,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: _restart,
                    icon: const Icon(Icons.replay_rounded),
                    label: const Text('Volver a cazar'),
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
    ];
  }
}
