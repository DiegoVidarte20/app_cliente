import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../domain/auth_repository.dart';
import '../domain/login_draft.dart';
import 'auth_providers.dart';
import 'widgets/code_input.dart';

/// Figma: 02 · Login · Código OTP
class LoginCodeScreen extends ConsumerStatefulWidget {
  const LoginCodeScreen({super.key, required this.draft});

  final LoginDraft draft;

  @override
  ConsumerState<LoginCodeScreen> createState() => _LoginCodeScreenState();
}

class _LoginCodeScreenState extends ConsumerState<LoginCodeScreen> {
  static const _resendSeconds = 45;

  final _code = TextEditingController();
  late final _changeTap = TapGestureRecognizer()..onTap = _changePhone;
  late final _resendTap = TapGestureRecognizer()..onTap = _resend;
  Timer? _timer;
  int _secondsLeft = _resendSeconds;
  bool _verifying = false;
  bool _resending = false;

  bool get _isComplete => _code.text.length == LoginDraft.codeLength;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _changeTap.dispose();
    _resendTap.dispose();
    _code.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timer?.cancel();
    _secondsLeft = _resendSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft == 0) timer.cancel();
    });
  }

  void _changePhone() => context.go(AppRoutes.login);

  void _showError(AuthException e) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(e.message)));
  }

  Future<void> _resend() async {
    if (_resending) return;
    setState(() => _resending = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .requestCode(phone: widget.draft.phone, dni: widget.draft.dni);
      if (!mounted) return;
      setState(() {
        _code.clear();
        _startCountdown();
      });
    } on AuthException catch (e) {
      if (mounted) _showError(e);
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  Future<void> _verify() async {
    if (!_isComplete || _verifying) return;
    setState(() => _verifying = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .verifyCode(phone: widget.draft.phone, code: _code.text);
      if (!mounted) return;
      ref.read(sessionProvider.notifier).start();
      context.go(AppRoutes.home);
    } on AuthException catch (e) {
      if (!mounted) return;
      _code.clear();
      _showError(e);
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(title: 'Ingresa el código', onBack: _changePhone),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    _sentTo(),
                    CodeInput(
                      controller: _code,
                      length: LoginDraft.codeLength,
                      enabled: !_verifying,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) => _verify(),
                    ),
                    _resendText(),
                    AppButton(
                      label: 'Verificar y entrar',
                      loading: _verifying,
                      onPressed: _isComplete ? _verify : null,
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const AppIcon(
                          AppIcons.shield,
                          size: 15,
                          color: AppColors.brand,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'No compartas este código con nadie, '
                            'ni con el técnico.',
                            style: AppText.note,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sentTo() {
    const strong = TextStyle(
      color: AppColors.text,
      fontWeight: FontWeight.w700,
    );

    return Text.rich(
      TextSpan(
        text: 'Lo enviamos por WhatsApp al ',
        children: [
          TextSpan(text: widget.draft.maskedPhone, style: strong),
          const TextSpan(text: ' · '),
          TextSpan(
            text: 'Cambiar',
            style: strong.copyWith(color: AppColors.brand),
            recognizer: _changeTap,
          ),
        ],
      ),
      style: AppText.body(14, color: AppColors.textSecondary, height: 1.4),
    );
  }

  Widget _resendText() {
    const strong = TextStyle(
      color: AppColors.text,
      fontWeight: FontWeight.w700,
    );
    final waiting = _secondsLeft > 0;

    return Text.rich(
      TextSpan(
        text: waiting ? '¿No te llegó? Reenviar en ' : '¿No te llegó? ',
        children: [
          waiting
              ? TextSpan(
                  text: '0:${_secondsLeft.toString().padLeft(2, '0')}',
                  style: strong,
                )
              : TextSpan(
                  text: _resending ? 'Enviando…' : 'Reenviar',
                  style: strong.copyWith(color: AppColors.brand),
                  recognizer: _resendTap,
                ),
        ],
      ),
      textAlign: TextAlign.center,
      style: AppText.body(
        13,
        weight: FontWeight.w600,
        color: AppColors.textSecondary,
        height: 1.4,
      ),
    );
  }
}
