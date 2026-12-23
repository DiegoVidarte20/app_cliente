import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_tag.dart';
import '../../../orders/domain/order.dart';
import '../../../orders/presentation/order_status.dart';
import '../../../request/presentation/widgets/category_grid.dart';

/// Acceso directo a la solicitud en curso. No está en el Figma: viene del
/// simulador.
class ActiveOrderCard extends StatelessWidget {
  const ActiveOrderCard({super.key, required this.order, required this.others});

  final Order order;

  /// Cuántas más hay en curso.
  final int others;

  String get _note {
    if (order.stage == OrderStage.offers) {
      if (order.pendingQuestions.firstOrNull case final id?) {
        return '${order.technicianOf(id)!.firstName} te hizo una pregunta.';
      }
      if (order.offers.isNotEmpty) {
        final prices = [for (final o in order.offers) o.price]..sort();
        return 'Desde ${formatMoney(prices.first)}. Compara y elige.';
      }
    }
    return statusOf(order).note ?? '';
  }

  @override
  Widget build(BuildContext context) {
    final status = statusOf(order);

    return Semantics(
      button: true,
      child: Material(
        color: AppColors.card,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.brand, width: 1.5),
        ),
        child: InkWell(
          onTap: () => openOrder(context, order),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              spacing: 10,
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.lime,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: AppIcon(order.category.icon, size: 18),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        order.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.body(
                          14,
                          weight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      Text(_note, style: AppText.note),
                      if (others > 0)
                        Text(
                          others == 1
                              ? 'y 1 solicitud más en curso'
                              : 'y $others solicitudes más en curso',
                          style: AppText.caption.copyWith(fontSize: 11),
                        ),
                    ],
                  ),
                ),
                AppTag(status.tag, tone: status.tone),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
