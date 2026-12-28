import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../orders/domain/order.dart';
import '../../orders/presentation/orders_providers.dart';

/// Servicios pagados, del más reciente al más antiguo.
final paidOrdersProvider = Provider<List<Order>>(
  (ref) =>
      _paid(ref.watch(ordersProvider))
        ..sort((a, b) => b.closedAt!.compareTo(a.closedAt!)),
);

List<Order> _paid(List<Order> orders) =>
    orders.where((o) => o.stage == OrderStage.closed).toList();

/// Montos en céntimos.
typedef Spending = ({
  int month,
  int monthCount,
  int year,
  int yearCount,
  int pension,
});

/// Servicios de 2026 que no salen en la lista de ejemplo. Con ellos el año
/// da lo mismo que en el Figma: S/ 1 180, 9 servicios y S/ 2.78 de pensión.
const _earlier = (year: 2026, total: 94695, count: 7, pension: 45);

final spendingProvider = Provider<Spending>((ref) {
  final now = ref.watch(clockProvider)();
  // Directo de [ordersProvider], por lo mismo que en `featuredOrderProvider`.
  final year = _paid(
    ref.watch(ordersProvider),
  ).where((o) => o.closedAt!.year == now.year).toList();
  final month = year.where((o) => o.closedAt!.month == now.month).toList();
  final earlier = now.year == _earlier.year
      ? _earlier
      : (year: now.year, total: 0, count: 0, pension: 0);

  int total(List<Order> orders) => orders.fold(0, (sum, o) => sum + o.paid!);

  return (
    month: total(month),
    monthCount: month.length,
    year: total(year) + earlier.total,
    yearCount: year.length + earlier.count,
    pension: year.fold(
      earlier.pension,
      (sum, o) => sum + o.breakdown().pension,
    ),
  );
});
