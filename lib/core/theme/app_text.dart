import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Sora para títulos, Manrope para todo lo demás.
///
/// El interlineado y el espaciado van siempre explícitos: si no, Flutter hereda
/// los de Material y el texto deja de coincidir con Figma.
abstract final class AppText {
  static TextStyle title(
    double size, {
    Color color = AppColors.text,
    double height = 1.26,
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: 'Sora',
    fontWeight: FontWeight.w700,
    fontSize: size,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );

  static TextStyle body(
    double size, {
    FontWeight weight = FontWeight.w500,
    Color color = AppColors.text,
    double height = 1.366,
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: 'Manrope',
    fontWeight: weight,
    fontSize: size,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );

  /// Notas y ayudas en gris.
  static final note = body(
    12,
    weight: FontWeight.w600,
    color: AppColors.textSecondary,
    height: 1.4,
  );

  /// Dato corto en gris, de una línea.
  static final caption = body(
    12,
    weight: FontWeight.w600,
    color: AppColors.textSecondary,
  );

  /// Rótulos en mayúsculas: HOY, TU SOLICITUD…
  static TextStyle overline({Color color = AppColors.textSecondary}) =>
      body(11, weight: FontWeight.w800, color: color, letterSpacing: 0.6);
}
