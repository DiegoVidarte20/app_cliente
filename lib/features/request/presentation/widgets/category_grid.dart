import 'package:flutter/material.dart';

import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_selectable.dart';
import '../../../../core/widgets/assistant_avatar.dart';
import '../../domain/service_category.dart';

extension ServiceCategoryLook on ServiceCategory {
  AppIcons get icon => switch (this) {
    ServiceCategory.gasfiteria => AppIcons.gasfiteria,
    ServiceCategory.electricidad => AppIcons.electricidad,
    ServiceCategory.cerrajeria => AppIcons.cerrajeria,
    ServiceCategory.limpieza => AppIcons.limpieza,
    ServiceCategory.pintura => AppIcons.pintura,
    ServiceCategory.aire => AppIcons.aire,
  };

  /// Quien guía la solicitud.
  Assistant get assistant => switch (this) {
    ServiceCategory.limpieza => Assistant.rosita,
    ServiceCategory.pintura || ServiceCategory.cerrajeria => Assistant.carlos,
    _ => Assistant.juan,
  };
}

/// Grilla de categorías: 3 columnas en Inicio, 2 en Nueva solicitud.
class CategoryGrid extends StatelessWidget {
  const CategoryGrid({
    super.key,
    required this.columns,
    required this.spacing,
    required this.onSelected,
    this.selected,
    this.selectable = false,
  });

  final int columns;
  final double spacing;
  final ValueChanged<ServiceCategory> onSelected;
  final ServiceCategory? selected;
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    const all = ServiceCategory.values;

    return Column(
      spacing: spacing,
      children: [
        for (var start = 0; start < all.length; start += columns)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: spacing,
              children: [
                for (final c in all.skip(start).take(columns))
                  Expanded(child: _tile(c)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _tile(ServiceCategory c) => AppSelectable(
    onTap: () => onSelected(c),
    selected: c == selected,
    selectable: selectable,
    radius: 16,
    borderWidth: 1,
    minHeight: 80,
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
    child: Column(
      spacing: 6,
      children: [
        AppIcon(c.icon, size: 26),
        Text(
          c.label,
          textAlign: TextAlign.center,
          style: AppText.body(12.5, weight: FontWeight.w700),
        ),
      ],
    ),
  );
}
