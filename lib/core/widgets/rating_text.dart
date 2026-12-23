import 'package:flutter/material.dart';

/// Texto con una estrella delante: "★ 4.7 · 89 trabajos". [before] va antes de
/// la estrella. La estrella es un
/// ícono porque la fuente no la trae.
class RatingText extends StatelessWidget {
  const RatingText(
    this.text, {
    super.key,
    required this.style,
    this.before = '',
  });

  final String text;
  final String before;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        text: before,
        children: [
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Icon(
              Icons.star,
              size: style.fontSize! + 1,
              color: style.color,
              semanticLabel: 'Calificación',
            ),
          ),
          TextSpan(text: ' $text'),
        ],
      ),
      style: style,
    );
  }
}
