import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';

/// Círculo de "elegido". Solo dibuja: el toque lo maneja la fila.
class AppRadioDot extends StatelessWidget {
  const AppRadioDot({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: AppColors.card,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? AppColors.brand : AppColors.textSecondary,
          width: selected ? 6 : 1.5,
        ),
      ),
    );
  }
}

/// Interruptor. El área de toque es más alta que el dibujo.
class AppSwitch extends StatelessWidget {
  const AppSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  /// Para lectores de pantalla.
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      // Se lee aparte de la fila que lo contiene.
      container: true,
      toggled: value,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 38,
            height: 22,
            padding: const EdgeInsets.all(3),
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            decoration: BoxDecoration(
              color: value ? AppColors.brand : AppColors.textSecondary,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Container(
              width: 16,
              height: 16,
              decoration: const BoxDecoration(
                color: AppColors.card,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Casilla con su texto; se marca tocando cualquiera de los dos.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox(
    this.text, {
    super.key,
    required this.value,
    required this.onChanged,
  });

  final String text;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        checked: value,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(!value),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Container(
                width: 18,
                height: 18,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: value ? AppColors.brand : AppColors.card,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: AppColors.brand, width: 1.5),
                ),
                child: value
                    ? const AppIcon(
                        AppIcons.check,
                        size: 12,
                        color: AppColors.onBrand,
                      )
                    : null,
              ),
              Expanded(
                child: Text(
                  text,
                  style: AppText.body(12, weight: FontWeight.w600, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
