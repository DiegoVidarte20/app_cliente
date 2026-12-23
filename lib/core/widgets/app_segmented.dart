import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';

typedef AppSegment<T> = ({T value, String label, AppIcons? icon, Color? color});

/// Barra gris con opciones; la elegida resalta en blanco.
class AppSegmented<T> extends StatelessWidget {
  const AppSegmented({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelected,
    this.height = 34,
  });

  final List<AppSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onSelected;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        spacing: 4,
        children: [
          for (final segment in segments) Expanded(child: _segment(segment)),
        ],
      ),
    );
  }

  Widget _segment(AppSegment<T> segment) {
    final on = segment.value == selected;
    final color = on ? AppColors.text : AppColors.textSecondary;

    return Semantics(
      button: true,
      selected: on,
      child: Material(
        color: on ? AppColors.card : Colors.transparent,
        elevation: on ? 1 : 0,
        shadowColor: Colors.black26,
        borderRadius: BorderRadius.circular(9),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onSelected(segment.value),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 6,
              children: [
                if (segment.icon != null)
                  AppIcon(
                    segment.icon!,
                    size: 17,
                    color: on ? segment.color ?? color : color,
                  ),
                Flexible(
                  child: Text(
                    segment.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.body(
                      13,
                      weight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
