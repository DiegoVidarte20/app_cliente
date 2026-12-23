import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Campo de varias líneas, con etiqueta opcional encima.
class AppTextArea extends StatelessWidget {
  const AppTextArea({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.onChanged,
    this.radius = 12,
  });

  final TextEditingController controller;
  final String? label;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final double radius;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: color, width: 1.5),
      gapPadding: 0,
    );

    final field = Semantics(
      label: label,
      child: TextField(
        controller: controller,
        minLines: 2,
        maxLines: 5,
        maxLength: 300,
        textCapitalization: TextCapitalization.sentences,
        onChanged: onChanged,
        style: AppText.body(14, height: 1.4),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: AppColors.card,
          counterText: '',
          hintText: hint,
          hintStyle: AppText.body(
            14,
            height: 1.4,
            color: AppColors.textSecondary,
          ),
          contentPadding: EdgeInsets.fromLTRB(
            radius + 1.5,
            12.4,
            radius + 1.5,
            12.4,
          ),
          enabledBorder: border(AppColors.border),
          focusedBorder: border(AppColors.brand),
        ),
      ),
    );
    if (label == null) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        ExcludeSemantics(
          child: Text(label!, style: AppText.body(13, weight: FontWeight.w700)),
        ),
        field,
      ],
    );
  }
}
