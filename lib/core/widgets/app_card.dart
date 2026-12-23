import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Tarjeta con borde. Los hijos van en columna, a todo el ancho.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.children,
    this.color = AppColors.card,
    this.borderColor = AppColors.border,
    this.borderWidth = 1,
    this.spacing = 10,
  });

  final List<Widget> children;
  final Color color;
  final Color borderColor;
  final double borderWidth;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing,
        children: children,
      ),
    );
  }
}
