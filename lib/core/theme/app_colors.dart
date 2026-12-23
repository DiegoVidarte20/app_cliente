import 'package:flutter/material.dart';

/// Paleta "Original CHAMBA" (colección CHAMBA · Colores de Figma).
/// Para cambiar de paleta basta con editar los valores de este archivo.
abstract final class AppColors {
  // fondo/*
  static const screen = Color(0xFFF4F6F8);
  static const card = Color(0xFFFFFFFF);
  static const soft = Color(0xFFEEF1F5);
  static const map = Color(0xFFDCE3EC);

  // texto/* y borde/linea
  static const text = Color(0xFF0F1F3D);
  static const textSecondary = Color(0xFF5B6577);
  static const border = Color(0xFFE3E7EC);

  // marca/*
  static const brand = Color(0xFF0F1F3D);
  static const onBrand = Color(0xFFFFFFFF);
  static const onBrandSoft = Color(0xFFC9D2E3);
  static const brandBorder = Color(0xFF3A4D73);
  static const lime = Color(0xFFD4F24B);
  static const orange = Color(0xFFF0782C);

  // estado/*
  static const success = Color(0xFF1E8E5A);
  static const successSoft = Color(0xFFE4F3EA);
  static const warning = Color(0xFF8A5A00);
  static const warningSoft = Color(0xFFFFF1D6);
  static const error = Color(0xFFB3261E);
  static const errorSoft = Color(0xFFFBE7E5);

  // asistente/*
  static const rosita = Color(0xFFFFE9DA);
  static const juan = Color(0xFFDCE9FF);
  static const carlos = Color(0xFFE6F2DD);
  static const martin = Color(0xFFF3E3FF);

  // Medios de pago: fijos, no cambian con la paleta.
  static const yape = Color(0xFF6A2BB5);
  static const yapeSoft = Color(0xFFF1E8FB);
  static const plin = Color(0xFF0E8A7E);
  static const plinSoft = Color(0xFFE2F6F4);
}
