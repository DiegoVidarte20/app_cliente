import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import 'app_icon.dart';
import 'icon_note.dart';

/// Aviso gris con ícono.
class NoticeBox extends StatelessWidget {
  const NoticeBox(this.text, {super.key, this.icon = AppIcons.shield});

  final String text;
  final AppIcons icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconNote(
        text,
        icon: icon,
        iconSize: 16,
        iconColor: AppColors.brand,
        spacing: 8,
      ),
    );
  }
}
