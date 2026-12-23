import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_text.dart';

/// Campo de texto con borde de 1.5 que se pone del color de marca al enfocarlo.
/// La etiqueta va aparte (encima); [semanticLabel] es la que leen los lectores
/// de pantalla.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.semanticLabel,
    this.hint,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.obscureText = false,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String semanticLabel;
  final String? hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final bool obscureText;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  static OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    gapPadding: 0,
    borderSide: BorderSide(color: color, width: 1.5),
  );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        textInputAction: textInputAction,
        textCapitalization: textCapitalization,
        autofillHints: autofillHints,
        obscureText: obscureText,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        style: AppText.body(14),
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: AppColors.card,
          hintText: hint,
          hintStyle: AppText.body(14, color: AppColors.textSecondary),
          constraints: const BoxConstraints(minHeight: 46),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 13.5,
            vertical: 13.4,
          ),
          suffixIcon: suffix,
          suffixIconConstraints: const BoxConstraints(minHeight: 40),
          enabledBorder: _border(AppColors.border),
          focusedBorder: _border(AppColors.brand),
        ),
      ),
    );
  }
}
