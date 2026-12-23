import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';

/// Tarjeta con filas separadas por una línea.
class AppListCard extends StatelessWidget {
  const AppListCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0)
              const Divider(
                height: 1,
                indent: 13,
                endIndent: 13,
                color: AppColors.soft,
              ),
            child,
          ],
        ],
      ),
    );
  }
}

class AppListRow extends StatelessWidget {
  const AppListRow({
    super.key,
    required this.leading,
    required this.title,
    this.detail,
    this.tag,
    this.trailing,
    this.onTap,
    this.selected,
    this.titleSize = 14,
  });

  final Widget leading;
  final String title;
  final String? detail;
  final Widget? tag;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Solo para filas que se eligen entre varias.
  final bool? selected;
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
          child: Row(
            spacing: 12,
            children: [
              leading,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          title,
                          style: AppText.body(
                            titleSize,
                            weight: FontWeight.w700,
                          ),
                        ),
                        ?tag,
                      ],
                    ),
                    if (detail != null) Text(detail!, style: AppText.note),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// Ícono dentro de un cuadrito de color.
class AppIconBox extends StatelessWidget {
  const AppIconBox(
    this.icon, {
    super.key,
    this.background = AppColors.soft,
    this.color = AppColors.text,
    this.size = 38,
  });

  final AppIcons icon;
  final Color background;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(11),
      ),
      child: AppIcon(icon, size: size / 2, color: color),
    );
  }
}
