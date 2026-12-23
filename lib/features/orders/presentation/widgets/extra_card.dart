import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/order.dart';
import '../orders_providers.dart';

/// El técnico pide ampliar el presupuesto. No está en el Figma del cliente: es
/// la otra mitad de "13b · Ampliar presupuesto" de Chamba Pro.
class ExtraCard extends ConsumerWidget {
  const ExtraCard({super.key, required this.order, required this.extra});

  final Order order;
  final BudgetExtra extra;

  void _decide(WidgetRef ref, bool approve) =>
      ref.read(ordersProvider.notifier).decideExtra(order.id, approve: approve);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = order.chosen!.technician.firstName;

    return AppCard(
      color: AppColors.warningSoft,
      borderColor: AppColors.warning,
      borderWidth: 1.5,
      spacing: 8,
      children: [
        Text(
          'AMPLIACIÓN DE PRESUPUESTO',
          style: AppText.overline(color: AppColors.warning),
        ),
        Text(
          extra.concept,
          style: AppText.body(14, weight: FontWeight.w700, height: 1.4),
        ),
        Text(
          '$name lo encontró durante el trabajo y espera tu respuesta.',
          style: AppText.note,
        ),
        _line('Costo extra', '+ ${formatMoney(extra.price)}'),
        _line(
          'Nuevo total',
          formatMoney(order.price + extra.price),
          strong: true,
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: AppButton(
                label: 'Rechazar',
                style: AppButtonStyle.secondary,
                small: true,
                onPressed: () => _decide(ref, false),
              ),
            ),
            Expanded(
              child: AppButton(
                label: 'Aprobar',
                small: true,
                onPressed: () => _decide(ref, true),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _line(String label, String value, {bool strong = false}) => Row(
    spacing: 10,
    children: [
      Expanded(
        child: Text(
          label,
          style: strong
              ? AppText.body(13, weight: FontWeight.w700)
              : AppText.body(12.5),
        ),
      ),
      Text(
        value,
        style: strong
            ? AppText.title(18)
            : AppText.body(12.5, weight: FontWeight.w700),
      ),
    ],
  );
}
