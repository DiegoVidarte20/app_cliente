import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_bottom_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_text_field.dart';
import '../domain/auth_repository.dart';
import '../domain/login_draft.dart';
import 'auth_providers.dart';
import 'phone_input_formatter.dart';
import 'widgets/phone_field.dart';

/// Figma: 01 · Login · Celular
class LoginPhoneScreen extends ConsumerStatefulWidget {
  const LoginPhoneScreen({super.key});

  @override
  ConsumerState<LoginPhoneScreen> createState() => _LoginPhoneScreenState();
}

class _LoginPhoneScreenState extends ConsumerState<LoginPhoneScreen> {
  final _phone = TextEditingController();
  final _dni = TextEditingController();
  bool _sending = false;

  String get _phoneDigits => PhoneInputFormatter.digitsOf(_phone.text);

  bool get _isValid =>
      LoginDraft.isValidPhone(_phoneDigits) && LoginDraft.isValidDni(_dni.text);

  @override
  void dispose() {
    _phone.dispose();
    _dni.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    if (!_isValid || _sending) return;
    FocusScope.of(context).unfocus();
    final draft = LoginDraft(phone: _phoneDigits, dni: _dni.text);

    setState(() => _sending = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .requestCode(phone: draft.phone, dni: draft.dni);
      if (!mounted) return;
      ref.read(loginDraftProvider.notifier).save(draft);
      context.go(AppRoutes.loginCode);
    } on AuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // En Figma el logo está a 64 del borde superior, barra de estado incluida.
    final top = math.max(64.0, MediaQuery.viewPaddingOf(context).top + 20);

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, top, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [const _Hero(), const SizedBox(height: 28), _form()],
              ),
            ),
          ),
          AppBottomAction(
            spacing: 10,
            children: [
              AppButton(
                label: 'Enviar código por WhatsApp',
                icon: AppIcons.chat,
                loading: _sending,
                onPressed: _isValid ? _sendCode : null,
              ),
              const _LegalText(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _form() {
    final label = AppText.body(13, weight: FontWeight.w700);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExcludeSemantics(child: Text('Tu celular', style: label)),
        const SizedBox(height: 6),
        PhoneField(
          fieldKey: const Key('login_phone'),
          controller: _phone,
          semanticLabel: 'Tu celular',
          textInputAction: TextInputAction.next,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 14),
        ExcludeSemantics(child: Text('DNI', style: label)),
        const SizedBox(height: 6),
        AppTextField(
          key: const Key('login_dni'),
          controller: _dni,
          semanticLabel: 'DNI',
          hint: '8 dígitos',
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(8),
          ],
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _sendCode(),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const AppIcon(
              AppIcons.shield,
              size: 13,
              color: AppColors.textSecondary,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                'Va en tus boletas y suma a tu 1 % de pensión',
                style: AppText.note,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  static const _seals = [
    (AppIcons.shield, 'Técnicos verificados'),
    (AppIcons.wallet, 'Precio cerrado'),
    (AppIcons.list, 'Garantía y boleta'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      spacing: 14,
      children: [
        ExcludeSemantics(
          child: Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.brand,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'C',
              textScaler: TextScaler.noScaling,
              style: AppText.title(30, color: AppColors.onBrand),
            ),
          ),
        ),
        Text('CHAMBA', style: AppText.title(16, letterSpacing: 1.28)),
        Text(
          'Técnicos verificados.\nPagas al terminar.',
          textAlign: TextAlign.center,
          style: AppText.title(26, height: 1.18),
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              for (final (icon, text) in _seals)
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.soft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 5,
                      children: [
                        AppIcon(icon, size: 18, color: AppColors.brand),
                        Text(
                          text,
                          textAlign: TextAlign.center,
                          style: AppText.body(
                            11.5,
                            weight: FontWeight.w600,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LegalText extends StatelessWidget {
  const _LegalText();

  @override
  Widget build(BuildContext context) {
    const link = TextStyle(color: AppColors.brand, fontWeight: FontWeight.w700);

    // TODO: abrir los documentos cuando existan los textos legales.
    return Text.rich(
      const TextSpan(
        text: 'Al continuar aceptas los ',
        children: [
          TextSpan(text: 'Términos', style: link),
          TextSpan(text: ' y la '),
          TextSpan(text: 'Política de privacidad', style: link),
        ],
      ),
      textAlign: TextAlign.center,
      style: AppText.body(
        11,
        weight: FontWeight.w600,
        color: AppColors.textSecondary,
        height: 1.4,
      ),
    );
  }
}
