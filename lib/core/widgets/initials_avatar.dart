import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Círculo gris con iniciales, mientras no haya foto.
class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar(this.initials, {super.key, this.size = 40});

  final String initials;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.map,
          shape: BoxShape.circle,
        ),
        child: Text(
          initials,
          textScaler: TextScaler.noScaling,
          style: AppText.title((size * 0.35).roundToDouble()),
        ),
      ),
    );
  }
}
