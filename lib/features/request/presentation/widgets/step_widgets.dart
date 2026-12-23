import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_selectable.dart';
import '../../../../core/widgets/app_toggles.dart';
import '../../../../core/widgets/assistant_avatar.dart';

/// Barra de avance bajo el encabezado.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Container(
        height: 8,
        clipBehavior: Clip.antiAlias,
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(999),
        ),
        child: AnimatedFractionallySizedBox(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          alignment: Alignment.centerLeft,
          widthFactor: value,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.brand,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ),
    );
  }
}

/// Consejo del asistente en una sola línea.
class GuidePill extends StatelessWidget {
  const GuidePill(this.assistant, this.text, {super.key});

  final Assistant assistant;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 4, 14, 4),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        spacing: 8,
        children: [
          AssistantAvatar(assistant, size: 28),
          Expanded(
            child: Text(text, style: AppText.body(12, weight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

class StepQuestion extends StatelessWidget {
  const StepQuestion(this.title, {super.key, this.hint});

  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: AppText.title(22, height: 1.2)),
        ),
        if (hint != null) Text(hint!, style: AppText.note),
      ],
    );
  }
}

/// Opción a todo el ancho con círculo a la izquierda.
class RadioOption extends StatelessWidget {
  const RadioOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppSelectable(
      onTap: onTap,
      selected: selected,
      minHeight: 52,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        spacing: 12,
        children: [
          AppRadioDot(selected: selected),
          Expanded(
            child: Text(
              label,
              style: AppText.body(
                14.5,
                weight: selected ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
