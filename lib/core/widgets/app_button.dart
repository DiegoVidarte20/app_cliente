import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';
import 'app_icon.dart';

enum AppButtonStyle {
  primary(AppColors.brand, AppColors.onBrand, null),
  lime(AppColors.lime, AppColors.text, null),

  /// Blanco con borde.
  secondary(AppColors.card, AppColors.text, AppColors.border),

  /// Solo borde.
  ghost(Colors.transparent, AppColors.text, AppColors.border),

  /// Solo borde, sobre una tarjeta del color de marca.
  ghostOnBrand(Colors.transparent, AppColors.onBrand, AppColors.brandBorder);

  const AppButtonStyle(this.background, this.foreground, this.border);

  final Color background;
  final Color foreground;
  final Color? border;
}

/// Botón de la app. Sin [onPressed] se ve apagado (opacidad 0.3, como en Figma).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.style = AppButtonStyle.primary,
    this.small = false,
    this.expand = true,
    this.icon,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonStyle style;
  final bool small;

  /// Falso: mide lo que su texto, para ir al lado de otras cosas.
  final bool expand;
  final AppIcons? icon;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;

    return Opacity(
      opacity: enabled || loading ? 1 : 0.3,
      child: FilledButton(
        onPressed: enabled ? onPressed : null,
        style: FilledButton.styleFrom(
          backgroundColor: style.background,
          foregroundColor: style.foreground,
          disabledBackgroundColor: style.background,
          disabledForegroundColor: style.foreground,
          minimumSize: Size(expand ? double.infinity : 0, small ? 40 : 48),
          padding: EdgeInsets.symmetric(horizontal: small ? 12 : 16),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          side: style.border == null
              ? null
              : BorderSide(color: style.border!, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(small ? 11 : 14),
          ),
          textStyle: AppText.body(small ? 13 : 14.5, weight: FontWeight.w700),
        ),
        child: loading
            ? SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: style.foreground,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    AppIcon(icon!, size: 18, color: style.foreground),
                    const SizedBox(width: 8),
                  ],
                  Flexible(child: Text(label, textAlign: TextAlign.center)),
                ],
              ),
      ),
    );
  }
}
