import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Pastilla para filtrar, elegir o responder rápido.
class AppChip extends StatelessWidget {
  const AppChip(
    this.label, {
    super.key,
    required this.onTap,
    this.selected,
    this.small = false,
  });

  final String label;
  final VoidCallback onTap;

  /// Null cuando es una acción y no una opción.
  final bool? selected;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final on = selected ?? false;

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
            child: Text(
              label,
              style: AppText.body(
                13,
                weight: FontWeight.w600,
                color: on ? AppColors.onBrand : AppColors.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
