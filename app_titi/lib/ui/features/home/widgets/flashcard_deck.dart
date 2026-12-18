// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../../domain/models/curriculum_models.dart';
import '../../../core/titi_theme.dart';

/// Interactive tap-to-flip flashcard deck for quick mobile and desktop study.
class FlashcardDeck extends StatefulWidget {
  /// Creates a [FlashcardDeck].
  const FlashcardDeck({
    super.key,
    required this.cards,
    required this.accentColor,
  });

  /// Cards displayed in this lesson.
  final List<FlashcardItem> cards;

  /// Subject accent color.
  final Color accentColor;

  @override
  State<FlashcardDeck> createState() => _FlashcardDeckState();
}

class _FlashcardDeckState extends State<FlashcardDeck> {
  int _index = 0;
  bool _flipped = false;

  void _goTo(int next) {
    setState(() {
      _index = next;
      _flipped = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.cards.isEmpty) return const SizedBox.shrink();
    final card = widget.cards[_index];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Flashcards rápidas',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: TitiTheme.navy,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: TitiTheme.sand,
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                'Tarjeta ${_index + 1} de ${widget.cards.length}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: TitiTheme.navy,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => setState(() => _flipped = !_flipped),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 240),
            transitionBuilder: (child, anim) =>
                FadeTransition(opacity: anim, child: child),
            child: _flipped
                ? _buildFace(
                    key: ValueKey('back-$_index'),
                    bg: const Color(0xFFE9F4F2),
                    border: TitiTheme.teal,
                    badge: 'RESPUESTA',
                    badgeColor: TitiTheme.teal,
                    mainText: card.backAnswer,
                    subText: card.example,
                    hint: 'Toca para volver a la pregunta',
                  )
                : _buildFace(
                    key: ValueKey('front-$_index'),
                    bg: TitiTheme.surface,
                    border: widget.accentColor.withValues(alpha: 0.45),
                    badge: card.frontTitle.toUpperCase(),
                    badgeColor: widget.accentColor,
                    mainText: card.frontPrompt,
                    subText: '',
                    hint: 'Toca la tarjeta para ver la respuesta',
                  ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            OutlinedButton.icon(
              onPressed: _index > 0 ? () => _goTo(_index - 1) : null,
              icon: const Icon(Icons.chevron_left_rounded, size: 18),
              label: const Text('Anterior'),
            ),
            Row(
              children: List.generate(widget.cards.length, (i) {
                final active = i == _index;
                return Container(
                  width: active ? 18 : 7,
                  height: 7,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: active ? widget.accentColor : TitiTheme.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                );
              }),
            ),
            FilledButton.icon(
              onPressed: _index < widget.cards.length - 1
                  ? () => _goTo(_index + 1)
                  : () => _goTo(0),
              icon: Icon(
                _index < widget.cards.length - 1
                    ? Icons.chevron_right_rounded
                    : Icons.replay_rounded,
                size: 18,
              ),
              label: Text(
                _index < widget.cards.length - 1 ? 'Siguiente' : 'Inicio',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFace({
    required Key key,
    required Color bg,
    required Color border,
    required String badge,
    required Color badgeColor,
    required String mainText,
    required String subText,
    required String hint,
  }) {
    return Container(
      key: key,
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 148),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: 1.6),
        boxShadow: [
          BoxShadow(
            color: TitiTheme.navy.withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  badge,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: badgeColor,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              Icon(Icons.touch_app_rounded, size: 18, color: badgeColor),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            mainText,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: TitiTheme.navy,
              height: 1.35,
            ),
          ),
          if (subText.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              subText,
              style: const TextStyle(
                fontSize: 13.5,
                color: TitiTheme.slate,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            hint,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: badgeColor,
            ),
          ),
        ],
      ),
    );
  }
}
