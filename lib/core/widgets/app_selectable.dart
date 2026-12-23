import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Caja que se puede elegir: al marcarla queda lima con borde de marca.
class AppSelectable extends StatelessWidget {
  const AppSelectable({
    super.key,
    required this.onTap,
    required this.child,
    this.selected = false,
    this.selectable = true,
    this.radius = 14,
    this.borderWidth = 1.5,
    this.padding = EdgeInsets.zero,
    this.minHeight = 0,
  });

  final VoidCallback onTap;
  final Widget child;
  final bool selected;

  /// En falso es un botón normal: el lector de pantalla no dice "elegido".
  final bool selectable;
  final double radius;
  final double borderWidth;
  final EdgeInsets padding;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final width = selected ? 2.0 : borderWidth;

    return Semantics(
      button: true,
      selected: selectable ? selected : null,
      child: Material(
        color: selected ? AppColors.lime : AppColors.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(
            color: selected ? AppColors.brand : AppColors.border,
            width: width,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding: padding + EdgeInsets.all(width),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
