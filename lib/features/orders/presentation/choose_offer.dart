import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_error_text.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/icon_note.dart';
import '../../profile/presentation/profile_providers.dart';
import '../domain/order.dart';
import '../domain/order_exception.dart';
import 'orders_providers.dart';

/// Elige al técnico y abre el servicio. Si pasa de S/ 300, primero cobra el
/// adelanto.
Future<void> chooseOffer(
  BuildContext context,
  WidgetRef ref,
  Order order,
  Offer offer,
) async {
  if (offer.advance > 0) {
    final paid = await showAppSheet<bool>(
      context,
      (context) => _AdvanceSheet(order: order, offer: offer),
      draggable: false,
    );
    if (paid != true || !context.mounted) return;
  } else {
    try {
      await ref.read(ordersProvider.notifier).choose(order.id, offer);
    } on Exception catch (e) {
      if (context.mounted) showAppSnack(context, orderErrorText(e));
      return;
    }
    if (!context.mounted) return;
  }
  context.go(AppRoutes.service(order.id));
}

/// No está en el Figma: la regla viene del simulador.
class _AdvanceSheet extends ConsumerStatefulWidget {
  const _AdvanceSheet({required this.order, required this.offer});

  final Order order;
  final Offer offer;

  @override
  ConsumerState<_AdvanceSheet> createState() => _AdvanceSheetState();
}

class _AdvanceSheetState extends ConsumerState<_AdvanceSheet> {
  bool _paying = false;
  String? _error;

  Future<void> _pay() async {
    if (_paying) return;
    setState(() {
      _paying = true;
      _error = null;
    });
    try {
      await ref
          .read(ordersProvider.notifier)
          .choose(widget.order.id, widget.offer);
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _paying = false;
        _error = orderErrorText(e);
      });
      return;
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final offer = widget.offer;
    final advance = formatMoney(offer.advance);

    return PopScope(
      canPop: !_paying,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Text('Paga un adelanto', style: AppText.title(19)),
          Text(
            'Los servicios de más de S/ 300 piden el 30 % para confirmar a '
            '${offer.technician.firstName}. Se descuenta de lo que pagas al '
            'terminar.',
            style: AppText.note,
          ),
          _line('Precio total', formatMoney(offer.price)),
          _line('Al terminar', formatMoney(offer.price - offer.advance)),
          const Divider(height: 1, color: AppColors.border),
          Row(
            spacing: 10,
            children: [
              Text('Ahora', style: AppText.body(14, weight: FontWeight.w700)),
              Expanded(
                child: Text(
                  advance,
                  textAlign: TextAlign.end,
                  style: AppText.title(26),
                ),
              ),
            ],
          ),
          IconNote(
            'Con ${ref.watch(profileProvider).defaultPaymentLabel}. Puedes '
            'cambiarlo en Perfil, Métodos de pago.',
          ),
          const SizedBox(height: 4),
          if (_error case final error?) AppErrorText(error),
          AppButton(
            label: 'Pagar $advance y elegir',
            loading: _paying,
            onPressed: _pay,
          ),
          AppButton(
            label: 'Volver',
            style: AppButtonStyle.ghost,
            onPressed: _paying ? null : () => Navigator.pop(context, false),
          ),
        ],
      ),
    );
  }

  Widget _line(String label, String value) => Row(
    spacing: 10,
    children: [
      Expanded(child: Text(label, style: AppText.note)),
      Text(value, style: AppText.body(12.5, weight: FontWeight.w700)),
    ],
  );
}
