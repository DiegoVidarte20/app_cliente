import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';

/// Nota gris con un ícono delante.
class IconNote extends StatelessWidget {
  const IconNote(
    this.text, {
    super.key,
    this.icon = AppIcons.shield,
    this.iconSize = 13,
    this.iconColor = AppColors.textSecondary,
    this.spacing = 6,
  });

  final String text;
  final AppIcons icon;
  final double iconSize;
  final Color iconColor;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: spacing,
      children: [
        AppIcon(icon, size: iconSize, color: iconColor),
        Expanded(child: Text(text, style: AppText.note)),
      ],
    );
  }
}
