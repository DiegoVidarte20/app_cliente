import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Contador redondo. Con [ring] lleva un aro del color de la pantalla.
class AppCountBadge extends StatelessWidget {
  const AppCountBadge(this.count, {super.key, this.ring = false});

  final int count;
  final bool ring;

  @override
  Widget build(BuildContext context) {
    final size = ring ? 22.0 : 18.0;

    return Container(
      height: size,
      constraints: BoxConstraints(minWidth: size),
      padding: const EdgeInsets.symmetric(horizontal: 3),
      decoration: BoxDecoration(
        color: AppColors.brand,
        borderRadius: BorderRadius.circular(size / 2),
        border: ring ? Border.all(color: AppColors.screen, width: 2) : null,
      ),
      child: Center(
        widthFactor: 1,
        child: Text(
          '$count',
          textScaler: TextScaler.noScaling,
          style: AppText.body(
            11,
            weight: FontWeight.w800,
            color: AppColors.onBrand,
          ),
        ),
      ),
    );
  }
}
