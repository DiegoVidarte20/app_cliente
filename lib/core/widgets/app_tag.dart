import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

enum AppTagTone {
  neutral(AppColors.soft, AppColors.text),
  lime(AppColors.lime, AppColors.text),
  success(AppColors.successSoft, AppColors.success),
  warning(AppColors.warningSoft, AppColors.warning),
  error(AppColors.errorSoft, AppColors.error);

  const AppTagTone(this.background, this.foreground);

  final Color background;
  final Color foreground;
}

/// Etiqueta en mayúsculas. Con [dot] lleva un punto delante ("en vivo").
class AppTag extends StatelessWidget {
  const AppTag(
    this.text, {
    super.key,
    this.tone = AppTagTone.lime,
    this.dot = false,
  });

  final String text;
  final AppTagTone tone;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          if (dot)
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: tone.foreground,
                shape: BoxShape.circle,
              ),
            ),
          Flexible(
            child: Text(
              text,
              style: AppText.body(
                10.5,
                weight: FontWeight.w800,
                color: tone.foreground,
                letterSpacing: 0.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
