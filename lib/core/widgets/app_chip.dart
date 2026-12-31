import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';

/// Pastilla para filtrar, elegir o responder rápido.
class AppChip extends StatelessWidget {
  const AppChip(
    this.label, {
    super.key,
    required this.onTap,
    this.selected,
    this.small = false,
    this.icon,
  });

  final String label;
  final VoidCallback onTap;

  /// Null cuando es una acción y no una opción.
  final bool? selected;
  final bool small;

  /// Ícono delante del texto.
  final AppIcons? icon;

  @override
  Widget build(BuildContext context) {
    final on = selected ?? false;
    final color = on ? AppColors.onBrand : AppColors.text;
    final text = Text(
      label,
      style: AppText.body(13, weight: FontWeight.w600, color: color),
    );

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: on ? AppColors.brand : AppColors.card,
        clipBehavior: Clip.antiAlias,
        shape: StadiumBorder(
          side: BorderSide(
            color: on ? AppColors.brand : AppColors.border,
            width: 1.5,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 14.5,
              vertical: small ? 7 : 10,
            ),
            child: icon == null
                ? text
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      AppIcon(icon!, size: 16, color: color),
                      Flexible(child: text),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
