import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../../domain/models/curriculum_models.dart';
import '../../../core/titi_theme.dart';

/// Displays an offline vector diagram or visual schematic tailored to [visualType].
class LessonVisualCard extends StatelessWidget {
  /// Creates a [LessonVisualCard].
  const LessonVisualCard({
    super.key,
    required this.visualType,
    required this.accentColor,
  });

  /// Diagram variant to render.
  final LessonVisualType visualType;

  /// Subject accent color.
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TitiTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: TitiTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_graph_rounded, size: 18, color: accentColor),
              const SizedBox(width: 8),
              const Text(
                'ESQUEMA VISUAL',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.9,
                  color: TitiTheme.slate,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildDiagram(),
        ],
      ),
    );
  }

  Widget _buildDiagram() {
    switch (visualType) {
      case LessonVisualType.signMatrix:
        return _gridBoxes(const [
          _BoxData('(+) × (+)', '= +', 'Amigo de amigo', TitiTheme.teal),
          _BoxData('(-) × (-)', '= +', 'Enemigo de enemigo', TitiTheme.teal),
          _BoxData('(+) × (-)', '= -', 'Amigo de enemigo', TitiTheme.coral),
          _BoxData('(-) × (+)', '= -', 'Enemigo de amigo', TitiTheme.coral),
        ]);
      case LessonVisualType.numberLineDebt:
        return SizedBox(
          height: 92,
          width: double.infinity,
          child: CustomPaint(painter: _NumberLinePainter()),
        );
      case LessonVisualType.pemdasPyramid:
        return _tierList(const [
          ('1. Paréntesis', '(  )  [  ]', TitiTheme.coral),
          ('2. Potencias y Raíces', 'x²   √x', Color(0xFFD98A2B)),
          ('3. × y ÷ (izq → der)', '×   ÷', TitiTheme.teal),
          ('4. Sumas y Restas', '+   -', TitiTheme.navy),
        ]);
      case LessonVisualType.fractionPie:
        return SizedBox(
          height: 112,
          width: double.infinity,
          child: CustomPaint(painter: _FractionPiePainter()),
        );
      case LessonVisualType.powerTree:
        return _chipFlow(
          'Base se repite según exponente:',
          const ['2³', '=', '2', '×', '2', '×', '2', '=', '8'],
          TitiTheme.coral,
        );
      case LessonVisualType.balanceBridge:
        return SizedBox(
          height: 100,
          width: double.infinity,
          child: CustomPaint(painter: _BridgeEquationPainter()),
        );
      case LessonVisualType.proportionBars:
        return _gridBoxes(const [
          _BoxData('Directa (X)', '↑ Más → ↑ Más', 'Multiplicas en cruz', TitiTheme.teal),
          _BoxData('Inversa (=)', '↑ Más → ↓ Menos', 'Multiplicas de frente', TitiTheme.coral),
        ]);
      case LessonVisualType.polynomialGroups:
        return _gridBoxes(const [
          _BoxData('Familia x²', '5x² - 2x² = 3x²', 'Solo con x²', TitiTheme.navy),
          _BoxData('Familia x', '3x + 1x = 4x', 'Solo con x', TitiTheme.teal),
          _BoxData('Números', '-2 - 4 = -6', 'Sin letra', TitiTheme.coral),
        ]);
      case LessonVisualType.areaSquare:
        return SizedBox(
          height: 145,
          width: double.infinity,
          child: CustomPaint(painter: _AreaSquarePainter()),
        );
      case LessonVisualType.coordinateLines:
        return SizedBox(
          height: 145,
          width: double.infinity,
          child: CustomPaint(painter: _CoordinateLinesPainter()),
        );
      case LessonVisualType.triangleTrig:
        return SizedBox(
          height: 140,
          width: double.infinity,
          child: CustomPaint(painter: _TriangleTrigPainter()),
        );
      case LessonVisualType.statsBars:
        return SizedBox(
          height: 130,
          width: double.infinity,
          child: CustomPaint(painter: _StatsChartPainter()),
        );
      case LessonVisualType.guardBodyguard:
        return _gridBoxes(const [
          _BoxData('el / tu / mi', 'SIN tilde', 'Guardaespaldas + cosa', TitiTheme.navy),
          _BoxData('él / tú / mí', 'CON tilde', 'Reemplaza a la persona', TitiTheme.teal),
        ]);
      case LessonVisualType.segaBuilding:
        return _tierList(const [
          ('Piso 4 · Sobreesdrújula', 'SIEMPRE lleva tilde', TitiTheme.teal),
          ('Piso 3 · Esdrújula', 'SIEMPRE lleva tilde', TitiTheme.teal),
          ('Piso 2 · Grave', 'Tilde si NO acaba en N, S, Vocal', Color(0xFFD98A2B)),
          ('Piso 1 · Aguda (última)', 'Tilde si acaba en N, S, Vocal', TitiTheme.coral),
        ]);
      case LessonVisualType.spellingShield:
        return _gridBoxes(const [
          _BoxData('M + B', 'tamBién, camBio', 'Siempre B tras M', TitiTheme.navy),
          _BoxData('N + V', 'inVierno, enViar', 'Siempre V tras N', TitiTheme.teal),
          _BoxData('Verbo -aba', 'cantaba, jugaba', 'Siempre con B', TitiTheme.coral),
          _BoxData('Z → C', 'pez → peces', 'Antes de E / I', Color(0xFFD98A2B)),
        ]);
      case LessonVisualType.fourRoles:
        return _gridBoxes(const [
          _BoxData('POR QUÉ', 'El Detective', 'Pregunta (directa o indirecta)', TitiTheme.coral),
          _BoxData('PORQUE', 'El Abogado', 'Responde o explica causa', TitiTheme.teal),
          _BoxData('EL PORQUÉ', 'Con Corbata', 'Sustantivo = "el motivo"', TitiTheme.navy),
          _BoxData('POR QUE', 'El Puente', 'Equivale a "por el cual"', Color(0xFFD98A2B)),
        ]);
      case LessonVisualType.trafficComma:
        return _tierList(const [
          ('ROJO · Prohibida', 'Nunca entre sujeto y verbo ("El niño, corrió" ✗)', TitiTheme.danger),
          ('ÁMBAR · Aclaración', 'Encierra incisos ("TITI, la app, ayuda mucho")', Color(0xFFD98A2B)),
          ('VERDE · Vocativo', 'Separa a quien llamas ("Profe, ya terminé")', TitiTheme.teal),
        ]);
      case LessonVisualType.grammarBlocks:
        return _gridBoxes(const [
          _BoxData('Sustantivo', 'Nombra', 'libro, Sofía, Quito', TitiTheme.navy),
          _BoxData('Adjetivo', 'Describe', 'azul, rápido, grande', TitiTheme.teal),
          _BoxData('Verbo', 'Acción', 'corrió, estudia', TitiTheme.coral),
          _BoxData('Adverbio', 'Invariable', 'muy, bien, ayer', Color(0xFFD98A2B)),
        ]);
      case LessonVisualType.syntaxTrain:
        return _chipFlow(
          'Estructura base:',
          const ['¿Quién + verbo?', '→', 'Sujeto', '+', 'Verbo + Complemento (Predicado)'],
          TitiTheme.teal,
        );
      case LessonVisualType.connectorSigns:
        return _gridBoxes(const [
          _BoxData('Giro / Contraste', 'sin embargo, aunque', 'Cambia dirección', TitiTheme.coral),
          _BoxData('Causa', 'porque, puesto que', 'Explica el origen', TitiTheme.navy),
          _BoxData('Resultado', 'por lo tanto, así que', 'Muestra efecto', TitiTheme.teal),
        ]);
      case LessonVisualType.readingPyramid:
        return _tierList(const [
          ('1. TEMA (2-4 palabras)', 'De qué trata sin verbo', TitiTheme.navy),
          ('2. IDEA PRINCIPAL', 'Qué afirma el texto (con verbo)', TitiTheme.teal),
          ('3. IDEAS SECUNDARIAS', 'Ejemplos, fechas y detalles', Color(0xFFD98A2B)),
        ]);
      case LessonVisualType.literaryPrism:
        return _gridBoxes(const [
          _BoxData('Símil', 'Usa "como / parece"', 'Tus ojos como luceros', TitiTheme.teal),
          _BoxData('Metáfora', 'Sin "como" (ES)', 'Tus ojos son luceros', TitiTheme.coral),
          _BoxData('Hipérbole', 'Exageración', 'Te llamé mil veces', TitiTheme.navy),
          _BoxData('Oxímoron', 'Opuestos juntos', 'Silencio atronador', Color(0xFFD98A2B)),
        ]);
      case LessonVisualType.essayPillars:
        return _tierList(const [
          ('Pilar 1 · TESIS', 'Tu postura clara y debatible', TitiTheme.coral),
          ('Pilar 2 · ARGUMENTOS', 'Pruebas, datos y citas que convencen', TitiTheme.navy),
          ('Pilar 3 · CONCLUSIÓN', 'Síntesis que cierra y confirma la tesis', TitiTheme.teal),
        ]);
      case LessonVisualType.apaCitation:
        return _gridBoxes(const [
          _BoxData('Parafraseo', '(Apellido, Año)', 'Con tus palabras', TitiTheme.teal),
          _BoxData('Textual < 40 pal.', '"..." (Apellido, Año, p. #)', 'Entre comillas', TitiTheme.navy),
          _BoxData('Textual ≥ 40 pal.', 'Bloque con sangría', 'Sin comillas', TitiTheme.coral),
        ]);
      case LessonVisualType.mcmMcdGrid:
        return _gridBoxes(const [
          _BoxData('MCM', 'Coincidir / Futuro', 'Todos al MAYOR exponente', TitiTheme.teal),
          _BoxData('MCD', 'Repartir exacto', 'Comunes al MENOR exponente', TitiTheme.coral),
        ]);
      case LessonVisualType.scientificScale:
        return _chipFlow(
          'La coma viajera (a × 10ⁿ):',
          const ['45 000', '← 4 saltos', '4,5 × 10⁴', '|', '0,007', '→ 3 saltos', '7 × 10⁻³'],
          TitiTheme.navy,
        );
      case LessonVisualType.inequalityLine:
        return _tierList(const [
          ('Abierto ( )  <  >', 'NO incluye al extremo', TitiTheme.teal),
          ('Cerrado [ ]  ≤  ≥', 'SÍ incluye al extremo', TitiTheme.navy),
          ('× o ÷ por NEGATIVO (-)', '¡Gira el signo! (< pasa a >)', TitiTheme.danger),
        ]);
      case LessonVisualType.geometryShapes:
        return _gridBoxes(const [
          _BoxData('Triángulo', 'A = (b × h) / 2', 'Ángulos suman 180°', TitiTheme.coral),
          _BoxData('Rectángulo', 'A = b × h', 'P = 2(b + h)', TitiTheme.navy),
          _BoxData('Círculo', 'A = πr²', 'Borde P = 2πr', TitiTheme.teal),
        ]);
      case LessonVisualType.logMirror:
        return _chipFlow(
          'El espejo de la potencia:',
          const ['log₂(8) = 3', '⟺', '2³ = 8', '|', 'log_b(1) = 0', '|', 'log_b(b) = 1'],
          TitiTheme.coral,
        );
      case LessonVisualType.calculusSlope:
        return _gridBoxes(const [
          _BoxData('Det. 2×2', 'ad - bc', 'Principal − Secundaria', TitiTheme.navy),
          _BoxData('Derivada xⁿ', 'n · xⁿ⁻¹', 'Baja y resta 1', TitiTheme.teal),
          _BoxData('Constante', 'd/dx(7) = 0', 'No cambia', TitiTheme.coral),
        ]);
      case LessonVisualType.syllableHiatus:
        return _gridBoxes(const [
          _BoxData('Fuertes', 'A · E · O', 'Dos juntas = HIATO (se separan)', TitiTheme.coral),
          _BoxData('Débiles', 'I · U', 'Con fuerte = DIPTONGO (juntas)', TitiTheme.teal),
          _BoxData('Con tilde', 'í · ú', 'Rompe el diptongo: pa-ís', TitiTheme.navy),
        ]);
      case LessonVisualType.wordRelations:
        return _gridBoxes(const [
          _BoxData('Sinónimo', 'Igual sentido', 'rápido / veloz', TitiTheme.teal),
          _BoxData('Antónimo', 'Opuesto', 'efímero / duradero', TitiTheme.coral),
          _BoxData('Homófono', 'Igual sonido', 'tuvo / tubo', TitiTheme.navy),
          _BoxData('Parónimo', 'Parecido', 'aptitud / actitud', Color(0xFFD98A2B)),
        ]);
      case LessonVisualType.verbTimeline:
        return _tierList(const [
          ('Indicativo', 'Hecho real ("Estudia hoy")', TitiTheme.navy),
          ('Subjuntivo', 'Deseo / duda ("Ojalá estudie")', TitiTheme.teal),
          ('Imperativo', 'Orden / consejo ("¡Estudia!")', TitiTheme.coral),
        ]);
      case LessonVisualType.languageVices:
        return _gridBoxes(const [
          _BoxData('Dequeísmo', 'Sobran "de"', 'Creo ESO → creo que', TitiTheme.danger),
          _BoxData('Queísmo', 'Falta "de"', 'Seguro DE ESO → de que', TitiTheme.coral),
          _BoxData('Pleonasmo', 'Redundancia', 'Subir para arriba ✗', TitiTheme.navy),
          _BoxData('Anfibología', 'Doble sentido', 'Frase ambigua', Color(0xFFD98A2B)),
        ]);
      case LessonVisualType.textTypesGrid:
        return _gridBoxes(const [
          _BoxData('Narrativo', 'Cámara de cine', 'Cuenta hechos', TitiTheme.navy),
          _BoxData('Descriptivo', 'Fotografía', 'Pinta detalles', TitiTheme.teal),
          _BoxData('Expositivo', 'Enciclopedia', 'Informa objetivo', Color(0xFFD98A2B)),
          _BoxData('Argumentativo', 'Juicio / Tesis', 'Convence con pruebas', TitiTheme.coral),
        ]);
      case LessonVisualType.literaryTimeline:
        return _chipFlow(
          'Línea del tiempo:',
          const ['Romanticismo (emoción)', '→', 'Realismo (sociedad)', '→', 'Modernismo (música)', '→', 'Vanguardia (ruptura)'],
          TitiTheme.teal,
        );
    }
  }

  Widget _gridBoxes(List<_BoxData> items) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth >= 500 && items.length >= 3
            ? (items.length == 3 ? 3 : 2)
            : (items.length == 2 && constraints.maxWidth >= 340 ? 2 : 1);
        final cardWidth = (constraints.maxWidth - (cols - 1) * 10) / cols;

        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: items.map((item) {
            return SizedBox(
              width: cardWidth,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: item.color.withValues(alpha: 0.35)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: item.color,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      item.main,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: TitiTheme.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.caption,
                      style: const TextStyle(
                        fontSize: 12,
                        color: TitiTheme.slate,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _tierList(List<(String, String, Color)> tiers) {
    return Column(
      children: tiers.map((tier) {
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 7),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: tier.$3.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border(left: BorderSide(color: tier.$3, width: 4)),
          ),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Text(
                  tier.$1,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: tier.$3,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 5,
                child: Text(
                  tier.$2,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                    color: TitiTheme.navy,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _chipFlow(String heading, List<String> tokens, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          heading,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: TitiTheme.slate,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: tokens.map((token) {
            final isOp = token == '=' || token == '×' || token == '+' || token == '→';
            return Container(
              padding: EdgeInsets.symmetric(
                horizontal: isOp ? 8 : 12,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: isOp ? Colors.transparent : color.withValues(alpha: 0.11),
                borderRadius: BorderRadius.circular(10),
                border: isOp ? null : Border.all(color: color.withValues(alpha: 0.35)),
              ),
              child: Text(
                token,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: isOp ? TitiTheme.slate : TitiTheme.navy,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _BoxData {
  const _BoxData(this.title, this.main, this.caption, this.color);
  final String title;
  final String main;
  final String caption;
  final Color color;
}

class _NumberLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height * 0.56;
    final left = 24.0;
    final right = size.width - 24.0;
    final linePaint = Paint()
      ..color = TitiTheme.navy
      ..strokeWidth = 2.5;
    canvas.drawLine(Offset(left, y), Offset(right, y), linePaint);

    final zeroX = left + (right - left) * 0.55;
    final step = (right - left) / 14;

    for (var i = -7; i <= 5; i++) {
      final x = zeroX + i * step;
      if (x < left || x > right) continue;
      canvas.drawLine(
        Offset(x, y - 5),
        Offset(x, y + 5),
        Paint()
          ..color = i == 0 ? TitiTheme.navy : TitiTheme.slate
          ..strokeWidth = i == 0 ? 2.5 : 1.3,
      );
      if (i == -8 || i == -5 || i == -3 || i == 0 || i == 4) {
        _drawLabel(canvas, '$i', Offset(x, y + 16), TitiTheme.navy, 11);
      }
    }

    // Arc showing -3 - 5 = -8 (moving left)
    final xMinus3 = zeroX - 3 * step;
    final xMinus8 = zeroX - 5 * step;
    final arcPaint = Paint()
      ..color = TitiTheme.coral
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    final path = Path()
      ..moveTo(xMinus3, y - 8)
      ..quadraticBezierTo((xMinus3 + xMinus8) / 2, 10, xMinus8, y - 8);
    canvas.drawPath(path, arcPaint);
    _drawLabel(
      canvas,
      'Deudas hacia la izquierda (-)',
      Offset(zeroX - 2.5 * step, 14),
      TitiTheme.coral,
      11.5,
    );
    _drawLabel(
      canvas,
      'Saldo (+)',
      Offset(zeroX + 2.5 * step, 14),
      TitiTheme.teal,
      11.5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _FractionPiePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height * 0.46;
    final r = math.min(34.0, size.width * 0.09);
    final cx1 = size.width * 0.19;
    final cx2 = size.width * 0.48;
    final cx3 = size.width * 0.79;

    _drawPie(canvas, Offset(cx1, cy), r, 2, 1, TitiTheme.coral, '1/2');
    _drawLabel(canvas, '+', Offset((cx1 + cx2) / 2, cy), TitiTheme.navy, 18);
    _drawPie(canvas, Offset(cx2, cy), r, 3, 1, TitiTheme.teal, '1/3');
    _drawLabel(canvas, '=', Offset((cx2 + cx3) / 2, cy), TitiTheme.navy, 18);
    _drawPie(canvas, Offset(cx3, cy), r, 6, 5, TitiTheme.navy, '5/6');
  }

  void _drawPie(
    Canvas canvas,
    Offset center,
    double radius,
    int total,
    int filled,
    Color color,
    String label,
  ) {
    final fillPaint = Paint()..color = color.withValues(alpha: 0.78);
    final bgPaint = Paint()..color = TitiTheme.sand;
    final strokePaint = Paint()
      ..color = TitiTheme.navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    canvas.drawCircle(center, radius, bgPaint);
    final sweep = (2 * math.pi) / total;
    for (var i = 0; i < filled; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2 + i * sweep,
        sweep,
        true,
        fillPaint,
      );
    }
    for (var i = 0; i < total; i++) {
      final angle = -math.pi / 2 + i * sweep;
      canvas.drawLine(
        center,
        Offset(
          center.dx + radius * math.cos(angle),
          center.dy + radius * math.sin(angle),
        ),
        strokePaint,
      );
    }
    canvas.drawCircle(center, radius, strokePaint);
    _drawLabel(canvas, label, Offset(center.dx, center.dy + radius + 15), TitiTheme.navy, 12.5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BridgeEquationPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final midX = size.width / 2;
    final bridgeRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(midX, 54), width: 46, height: 34),
      const Radius.circular(10),
    );
    canvas.drawRRect(bridgeRect, Paint()..color = TitiTheme.navy);
    _drawLabel(canvas, '=', Offset(midX, 54), Colors.white, 20);
    _drawLabel(canvas, '2x + 4', Offset(midX - 78, 54), TitiTheme.navy, 16);
    _drawLabel(canvas, '14 - 4', Offset(midX + 78, 54), TitiTheme.teal, 16);

    final arcPaint = Paint()
      ..color = TitiTheme.coral
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4;
    final path = Path()
      ..moveTo(midX - 58, 36)
      ..quadraticBezierTo(midX, 4, midX + 76, 36);
    canvas.drawPath(path, arcPaint);
    _drawLabel(canvas, '+4 cruza como -4', Offset(midX, 12), TitiTheme.coral, 12);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AreaSquarePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(116.0, size.width * 0.44);
    final left = (size.width - side) / 2;
    const top = 16.0;
    final split = side * 0.64;

    canvas.drawRect(
      Rect.fromLTWH(left, top, split, split),
      Paint()..color = TitiTheme.navy.withValues(alpha: 0.14),
    );
    canvas.drawRect(
      Rect.fromLTWH(left + split, top, side - split, split),
      Paint()..color = TitiTheme.coral.withValues(alpha: 0.18),
    );
    canvas.drawRect(
      Rect.fromLTWH(left, top + split, split, side - split),
      Paint()..color = TitiTheme.coral.withValues(alpha: 0.18),
    );
    canvas.drawRect(
      Rect.fromLTWH(left + split, top + split, side - split, side - split),
      Paint()..color = TitiTheme.teal.withValues(alpha: 0.2),
    );

    final border = Paint()
      ..color = TitiTheme.navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawRect(Rect.fromLTWH(left, top, side, side), border);
    canvas.drawLine(Offset(left + split, top), Offset(left + split, top + side), border);
    canvas.drawLine(Offset(left, top + split), Offset(left + side, top + split), border);

    _drawLabel(canvas, 'a²', Offset(left + split / 2, top + split / 2), TitiTheme.navy, 14);
    _drawLabel(canvas, 'ab', Offset(left + split + (side - split) / 2, top + split / 2), TitiTheme.coral, 12.5);
    _drawLabel(canvas, 'ab', Offset(left + split / 2, top + split + (side - split) / 2), TitiTheme.coral, 12.5);
    _drawLabel(canvas, 'b²', Offset(left + split + (side - split) / 2, top + split + (side - split) / 2), TitiTheme.teal, 12);
    _drawLabel(canvas, '(a + b)² = a² + 2ab + b²', Offset(size.width / 2, top + side + 14), TitiTheme.navy, 12.5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CoordinateLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * 0.45;
    final cy = size.height * 0.54;
    final axisPaint = Paint()
      ..color = TitiTheme.slate
      ..strokeWidth = 1.5;

    canvas.drawLine(Offset(cx - 110, cy), Offset(cx + 110, cy), axisPaint);
    canvas.drawLine(Offset(cx, cy - 55), Offset(cx, cy + 55), axisPaint);

    // Rising line
    canvas.drawLine(
      Offset(cx - 80, cy + 40),
      Offset(cx + 85, cy - 46),
      Paint()
        ..color = TitiTheme.teal
        ..strokeWidth = 2.8,
    );
    // Falling line
    canvas.drawLine(
      Offset(cx - 50, cy - 45),
      Offset(cx + 95, cy + 35),
      Paint()
        ..color = TitiTheme.coral
        ..strokeWidth = 2.8,
    );
    // Intersection dot
    final ix = cx + 22;
    final iy = cy - 13;
    canvas.drawCircle(Offset(ix, iy), 5.5, Paint()..color = TitiTheme.navy);
    _drawLabel(canvas, 'Solución (x, y)', Offset(ix + 54, iy - 16), TitiTheme.navy, 11.5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _TriangleTrigPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final left = size.width * 0.30;
    final right = size.width * 0.72;
    const top = 22.0;
    final bottom = size.height - 24.0;

    final path = Path()
      ..moveTo(left, bottom)
      ..lineTo(right, bottom)
      ..lineTo(left, top)
      ..close();

    canvas.drawPath(path, Paint()..color = TitiTheme.sand);
    canvas.drawPath(
      path,
      Paint()
        ..color = TitiTheme.navy
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4,
    );
    canvas.drawRect(
      Rect.fromLTWH(left, bottom - 14, 14, 14),
      Paint()
        ..color = TitiTheme.coral
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );

    _drawLabel(canvas, 'Opuesto (a)', Offset(left - 44, (top + bottom) / 2), TitiTheme.navy, 11.5);
    _drawLabel(canvas, 'Adyacente (b)', Offset((left + right) / 2, bottom + 14), TitiTheme.navy, 11.5);
    _drawLabel(canvas, 'Hipotenusa (c)', Offset((left + right) / 2 + 34, (top + bottom) / 2 - 10), TitiTheme.coral, 11.5);
    _drawLabel(canvas, 'θ', Offset(right - 22, bottom - 12), TitiTheme.teal, 13);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StatsChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const heights = [0.45, 0.70, 0.90, 0.65, 0.55];
    const labels = ['6', '7', '8', '9', '10'];
    final barW = math.min(34.0, size.width / 10);
    final gap = barW * 0.45;
    final totalW = heights.length * barW + (heights.length - 1) * gap;
    final startX = (size.width - totalW) / 2;
    final baseLine = size.height - 22.0;
    final maxH = size.height - 46.0;

    for (var i = 0; i < heights.length; i++) {
      final h = heights[i] * maxH;
      final x = startX + i * (barW + gap);
      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(x, baseLine - h, barW, h),
        topLeft: const Radius.circular(6),
        topRight: const Radius.circular(6),
      );
      canvas.drawRRect(
        rect,
        Paint()..color = i == 2 ? TitiTheme.coral : TitiTheme.teal.withValues(alpha: 0.75),
      );
      _drawLabel(canvas, labels[i], Offset(x + barW / 2, baseLine + 12), TitiTheme.navy, 11.5);
    }
    _drawLabel(canvas, 'Centro = Mediana (8)', Offset(size.width / 2, 10), TitiTheme.coral, 11.5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

void _drawLabel(
  Canvas canvas,
  String text,
  Offset center,
  Color color,
  double fontSize,
) {
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(canvas, Offset(center.dx - tp.width / 2, center.dy - tp.height / 2));
}
