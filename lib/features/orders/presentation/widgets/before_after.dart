import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';

/// Espacios para las fotos del antes y el después.
class BeforeAfter extends StatelessWidget {
  const BeforeAfter({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 8,
      children: [
        Expanded(child: _box('Antes', AppColors.map, AppColors.textSecondary)),
        Expanded(
          child: _box('Después', AppColors.successSoft, AppColors.success),
        ),
      ],
    );
  }

  Widget _box(String label, Color background, Color foreground) => Container(
    height: 70,
    padding: const EdgeInsets.all(6),
    alignment: Alignment.bottomLeft,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Text(
      label,
      style: AppText.body(10.5, weight: FontWeight.w700, color: foreground),
    ),
  );
}
