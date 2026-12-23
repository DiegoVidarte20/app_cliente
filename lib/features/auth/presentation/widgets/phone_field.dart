import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../phone_input_formatter.dart';

/// Celular peruano: prefijo fijo y número. Lo usan el login y Editar perfil.
class PhoneField extends StatelessWidget {
  const PhoneField({
    super.key,
    required this.controller,
    required this.semanticLabel,
    this.fieldKey,
    this.textInputAction,
    this.onChanged,
  });

  final TextEditingController controller;
  final String semanticLabel;
  final Key? fieldKey;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Container(
            constraints: const BoxConstraints(minHeight: 46),
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.soft,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: 1.5),
            ),
            child: Text(
              'PE +51',
              style: AppText.body(14, weight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: AppTextField(
              key: fieldKey,
              controller: controller,
              semanticLabel: semanticLabel,
              hint: '987 654 321',
              keyboardType: TextInputType.phone,
              textInputAction: textInputAction,
              autofillHints: const [AutofillHints.telephoneNumber],
              inputFormatters: const [PhoneInputFormatter()],
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
