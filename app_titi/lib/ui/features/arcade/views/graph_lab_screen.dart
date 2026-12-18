import 'dart:math' as math;

import 'package:app_titi/ui/core/titi_theme.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Interactive live graphing lab for Linear (`y = mx + b`) and Quadratic (`y = ax² + bx + c`) functions.
class GraphLabScreen extends StatefulWidget {
  /// Creates a [GraphLabScreen].
  const GraphLabScreen({super.key});

  @override
  State<GraphLabScreen> createState() => _GraphLabScreenState();
}

class _GraphLabScreenState extends State<GraphLabScreen> {
  bool _isQuadratic = false;
  double _m = 1.0;
  double _b = 1.0;
  double _a = 0.5;
  double _qb = 0.0;
  double _qc = -2.0;

  @override
  Widget build(BuildContext context) {
    final formula = _isQuadratic
        ? 'y = ${_fmt(_a)}x² ${_sign(_qb)}x ${_sign(_qc)}'
        : 'y = ${_fmt(_m)}x ${_sign(_b)}';

    final hint = _isQuadratic
        ? (_a > 0
            ? 'Como a > 0, la parábola sonríe (abre hacia ARRIBA).'
            : (_a < 0
                ? 'Como a < 0, la parábola está triste (abre hacia ABAJO).'
                : 'Con a = 0 se vuelve una recta.'))
        : (_m > 0
            ? 'Pendiente positiva: la recta SUBE de izquierda a derecha y corta en y = ${_fmt(_b)}.'
            : (_m < 0
                ? 'Pendiente negativa: la recta BAJA y corta en y = ${_fmt(_b)}.'
                : 'Pendiente cero: es una recta horizontal constante en y = ${_fmt(_b)}.'));

    return Scaffold(
      appBar: AppBar(title: const Text('Laboratorio de Gráficas')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Wrap(
                spacing: 10,
                children: [
                  ChoiceChip(
                    label: const Text('Recta (y = mx + b)'),
                    selected: !_isQuadratic,
                    onSelected: (_) => setState(() => _isQuadratic = false),
                  ),
                  ChoiceChip(
                    label: const Text('Parábola (y = ax² + bx + c)'),
                    selected: _isQuadratic,
                    onSelected: (_) => setState(() => _isQuadratic = true),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: TitiTheme.chalkboard,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          formula,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 260,
                        width: double.infinity,
                        child: CustomPaint(
                          painter: _InteractiveGraphPainter(
                            isQuadratic: _isQuadratic,
                            m: _m,
                            b: _b,
                            a: _a,
                            qb: _qb,
                            qc: _qc,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: TitiTheme.sand,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          hint,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: TitiTheme.navy,
                            fontSize: 13.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: _isQuadratic
                      ? Column(
                          children: [
                            _sliderRow(
                              'Apertura (a)',
                              _a,
                              -2,
                              2,
                              TitiTheme.coral,
                              (v) => setState(() => _a = v),
                            ),
                            _sliderRow(
                              'Giro (b)',
                              _qb,
                              -4,
                              4,
                              TitiTheme.teal,
                              (v) => setState(() => _qb = v),
                            ),
                            _sliderRow(
                              'Altura eje Y (c)',
                              _qc,
                              -4,
                              4,
                              TitiTheme.navy,
                              (v) => setState(() => _qc = v),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            _sliderRow(
                              'Pendiente (m)',
                              _m,
                              -4,
                              4,
                              TitiTheme.coral,
                              (v) => setState(() => _m = v),
                            ),
                            _sliderRow(
                              'Corte eje Y (b)',
                              _b,
                              -4,
                              4,
                              TitiTheme.teal,
                              (v) => setState(() => _b = v),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sliderRow(
    String label,
    double value,
    double min,
    double max,
    Color color,
    ValueChanged<double> onChanged,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 126,
          child: Text(
            '$label: ${_fmt(value)}',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: color,
              fontSize: 13.5,
            ),
          ),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: ((max - min) * 2).round(),
            activeColor: color,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  String _fmt(double v) => v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(1);

  String _sign(double v) {
    final abs = _fmt(v.abs());
    return v >= 0 ? '+ $abs' : '- $abs';
  }
}

class _InteractiveGraphPainter extends CustomPainter {
  _InteractiveGraphPainter({
    required this.isQuadratic,
    required this.m,
    required this.b,
    required this.a,
    required this.qb,
    required this.qc,
  });

  final bool isQuadratic;
  final double m;
  final double b;
  final double a;
  final double qb;
  final double qc;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final scale = math.min(size.width, size.height) / 12.0;

    final gridPaint = Paint()
      ..color = TitiTheme.border
      ..strokeWidth = 1;
    for (var i = -6; i <= 6; i++) {
      final gx = cx + i * scale;
      final gy = cy - i * scale;
      if (gx >= 0 && gx <= size.width) {
        canvas.drawLine(Offset(gx, 0), Offset(gx, size.height), gridPaint);
      }
      if (gy >= 0 && gy <= size.height) {
        canvas.drawLine(Offset(0, gy), Offset(size.width, gy), gridPaint);
      }
    }

    final axisPaint = Paint()
      ..color = TitiTheme.navy
      ..strokeWidth = 1.8;
    canvas.drawLine(Offset(0, cy), Offset(size.width, cy), axisPaint);
    canvas.drawLine(Offset(cx, 0), Offset(cx, size.height), axisPaint);

    final path = Path();
    var started = false;
    final xRange = (size.width / 2) / scale;
    for (var sx = -xRange; sx <= xRange; sx += 0.08) {
      final sy = isQuadratic ? (a * sx * sx + qb * sx + qc) : (m * sx + b);
      final px = cx + sx * scale;
      final py = cy - sy * scale;
      if (py < -200 || py > size.height + 200) {
        started = false;
        continue;
      }
      if (!started) {
        path.moveTo(px, py);
        started = true;
      } else {
        path.lineTo(px, py);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = isQuadratic ? TitiTheme.teal : TitiTheme.coral
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    final yIntercept = isQuadratic ? qc : b;
    final iy = cy - yIntercept * scale;
    if (iy >= 0 && iy <= size.height) {
      canvas.drawCircle(Offset(cx, iy), 5.5, Paint()..color = TitiTheme.navy);
    }
  }

  @override
  bool shouldRepaint(covariant _InteractiveGraphPainter oldDelegate) => true;
}
