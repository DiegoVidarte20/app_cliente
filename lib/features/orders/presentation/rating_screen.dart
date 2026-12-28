import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_bottom_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_error_text.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/app_toggles.dart';
import '../../../core/widgets/initials_avatar.dart';
import '../domain/order.dart';
import '../domain/order_exception.dart';
import 'orders_providers.dart';

/// Figma: 18d · Califica al técnico
class RatingScreen extends ConsumerStatefulWidget {
  const RatingScreen({super.key, required this.order, this.cashback});

  final Order order;

  /// Lo ganado con el pago que se acaba de hacer. Null: se califica después,
  /// desde Mis solicitudes o Historial.
  final int? cashback;

  @override
  ConsumerState<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends ConsumerState<RatingScreen> {
  static const _tags = [
    'Limpio',
    'Puntual',
    'Buen diagnóstico',
    'Explica bien',
  ];

  final _comment = TextEditingController();
  final _selected = <String>{};
  int _stars = 0;
  bool _sharePhotos = false;
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  /// Recién pagado va a Mis solicitudes; si no, vuelve a donde estaba.
  void _leave() => widget.cashback == null && context.canPop()
      ? context.pop()
      : context.go(AppRoutes.requests);

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref
          .read(ordersProvider.notifier)
          .rate(
            widget.order.id,
            stars: _stars,
            tags: _selected,
            comment: _comment.text.trim(),
            sharePhotos: _sharePhotos,
          );
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = orderErrorText(e);
      });
      return;
    }
    if (!mounted) return;
    showAppSnack(context, '¡Gracias por calificar!');
    _leave();
  }

  @override
  Widget build(BuildContext context) {
    final technician = widget.order.chosen!.technician;
    final top = math.max(56.0, MediaQuery.viewPaddingOf(context).top + 12);

    return PopScope(
      // Ya se pagó: atrás lleva a Mis solicitudes, no de vuelta al pago.
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_sending) _leave();
      },
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(18, top, 18, 16),
                child: Column(
                  spacing: 12,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        color: AppColors.successSoft,
                        shape: BoxShape.circle,
                      ),
                      child: const AppIcon(
                        AppIcons.check,
                        size: 30,
                        color: AppColors.success,
                      ),
                    ),
                    Text(
                      widget.cashback == null
                          ? 'Califica tu servicio'
                          : '¡Pago recibido!',
                      textAlign: TextAlign.center,
                      style: AppText.title(22),
                    ),
                    Text(
                      switch (widget.cashback) {
                        null => widget.order.title,
                        final cashback =>
                          'Boletas enviadas a tu correo · ganaste '
                              '${formatMoney(cashback)} en tu billetera',
                      },
                      textAlign: TextAlign.center,
                      style: AppText.note.copyWith(fontSize: 12.5),
                    ),
                    _form(technician.firstName, technician.initials),
                  ],
                ),
              ),
            ),
            AppBottomAction(
              children: [
                if (_error case final error?) AppErrorText(error),
                AppButton(
                  label: 'Enviar calificación',
                  loading: _sending,
                  onPressed: _stars == 0 ? null : _send,
                ),
                AppButton(
                  label: 'Ahora no',
                  style: AppButtonStyle.ghost,
                  small: true,
                  onPressed: _sending ? null : _leave,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _form(String name, String initials) => AppCard(
    spacing: 12,
    children: [
      Row(
        spacing: 10,
        children: [
          InitialsAvatar(initials, size: 36),
          Expanded(
            child: Text(
              '¿Cómo estuvo $name?',
              style: AppText.body(15, weight: FontWeight.w700),
            ),
          ),
        ],
      ),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 1; i <= 5; i++)
            IconButton(
              tooltip: i == 1 ? '1 estrella' : '$i estrellas',
              isSelected: i <= _stars,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 42, height: 48),
              onPressed: () => setState(() => _stars = i),
              icon: Icon(
                i <= _stars ? Icons.star : Icons.star_border,
                size: 36,
                color: i <= _stars ? AppColors.brand : AppColors.textSecondary,
              ),
            ),
        ],
      ),
      Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [
          for (final tag in _tags)
            AppChip(
              tag,
              small: true,
              selected: _selected.contains(tag),
              onTap: () => setState(
                () => _selected.contains(tag)
                    ? _selected.remove(tag)
                    : _selected.add(tag),
              ),
            ),
        ],
      ),
      AppTextField(
        controller: _comment,
        semanticLabel: 'Comentario',
        hint: 'Comentario (opcional)',
      ),
      // Apagado por defecto: publicar fotos de su casa lo decide el cliente.
      AppCheckbox(
        'Mostrar las fotos del antes y después en su perfil '
        '(sin tu dirección)',
        value: _sharePhotos,
        onChanged: (v) => setState(() => _sharePhotos = v),
      ),
    ],
  );
}
