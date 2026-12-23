import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_text.dart';

abstract final class AppTheme {
  static final light = ThemeData(
    fontFamily: 'Manrope',
    scaffoldBackgroundColor: AppColors.screen,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.brand,
      primary: AppColors.brand,
      onPrimary: AppColors.onBrand,
      surface: AppColors.card,
      onSurface: AppColors.text,
      error: AppColors.error,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: AppColors.brand,
      selectionHandleColor: AppColors.brand,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.text,
      contentTextStyle: AppText.body(13, color: AppColors.onBrand),
    ),
  );
}
