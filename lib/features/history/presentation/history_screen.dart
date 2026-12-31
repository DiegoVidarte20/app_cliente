import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_link.dart';
import '../../../core/widgets/app_list.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/icon_note.dart';
import '../../../core/widgets/rating_text.dart';
import '../../orders/domain/order.dart';
import '../../orders/domain/payment.dart';
import '../../orders/domain/wallet.dart';
import '../../orders/presentation/orders_providers.dart';
import '../../request/domain/service_category.dart';
import '../../request/presentation/widgets/category_grid.dart';
import 'history_providers.dart';

/// Figma: 20 · Mis gastos (Historial)
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  /// Null: todos.
  ServiceCategory? _category;

  @override
  Widget build(BuildContext context) {
    final paid = ref.watch(paidOrdersProvider);
    final categories = {for (final o in paid) o.category};
    final shown = paid
        .where((o) => _category == null || o.category == _category)
        .toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const AppHeader(title: 'Historial'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    _WalletCard(
                      wallet: ref.watch(walletProvider),
                      last: paid.firstOrNull,
                    ),
                    _Totals(ref.watch(spendingProvider)),
                    const _PensionNote(),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      child: Row(
                        spacing: 8,
                        children: [
                          for (final category in [null, ...categories])
                            AppChip(
                              category?.label ?? 'Todos',
                              icon: category?.icon ?? AppIcons.list,
                              selected: category == _category,
                              onTap: () => setState(() => _category = category),
                            ),
                        ],
                      ),
                    ),
                    for (final (i, order) in shown.indexed) ...[
                      if (i == 0 || !_sameMonth(order, shown[i - 1]))
                        Text(
                          formatMonth(order.closedAt!).toUpperCase(),
                          style: AppText.overline(),
                        ),
                      _PaidCard(order),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static bool _sameMonth(Order a, Order b) =>
      a.closedAt!.month == b.closedAt!.month &&
      a.closedAt!.year == b.closedAt!.year;
}

class _WalletCard extends StatelessWidget {
  const _WalletCard({required this.wallet, required this.last});

  final Wallet wallet;
  final Order? last;

  @override
  Widget build(BuildContext context) {
    final soft = AppText.caption.copyWith(
      fontSize: 11.5,
      color: AppColors.onBrandSoft,
    );
    final now = DateTime.now();
    final credits = wallet.creditsAt(now);
    final cashback = last?.breakdown().cashback;

    return AppCard(
      color: AppColors.brand,
      borderColor: AppColors.brand,
      spacing: 4,
      children: [
        Row(
          spacing: 6,
          children: [
            const AppIcon(
              AppIcons.wallet,
              size: 16,
              color: AppColors.onBrandSoft,
            ),
            Expanded(
              child: Text(
                'BILLETERA CHAMBA',
                style: soft.copyWith(letterSpacing: 0.6),
              ),
            ),
            // Cada abono vence por su lado: se avisa del más próximo.
            if (credits.firstOrNull case final next?)
              Text(
                credits.length == 1
                    ? 'caduca ${formatDay(next.expiresAt)}'
                    : '${formatMoney(next.amount)} caducan '
                          '${formatDay(next.expiresAt)}',
                style: soft,
              ),
          ],
        ),
        Text(
          formatMoney(wallet.balanceAt(now)),
          style: AppText.title(32, color: AppColors.onBrand),
        ),
        Text(
          [
            'Se usa en la tarifa CHAMBA',
            if (cashback != null)
              'ganaste ${formatMoney(cashback)} en tu último servicio',
          ].join(' · '),
          style: AppText.note.copyWith(color: AppColors.onBrandSoft),
        ),
      ],
    );
  }
}

class _Totals extends StatelessWidget {
  const _Totals(this.spending);

  final Spending spending;

  static String _services(int n) => n == 1 ? '1 servicio' : '$n servicios';

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          _box(
            AppIcons.clock,
            'Este mes',
            formatSoles(spending.month),
            _services(spending.monthCount),
          ),
          _box(
            AppIcons.factura,
            'Este año',
            formatSoles(spending.year),
            _services(spending.yearCount),
          ),
          _box(
            AppIcons.shield,
            'A tu pensión',
            formatMoney(spending.pension),
            'este año',
            highlight: true,
          ),
        ],
      ),
    );
  }

  Widget _box(
    AppIcons icon,
    String label,
    String value,
    String detail, {
    bool highlight = false,
  }) {
    final soft = AppText.caption.copyWith(
      fontSize: 11,
      color: highlight ? AppColors.success : AppColors.textSecondary,
    );

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
        decoration: BoxDecoration(
          color: highlight ? AppColors.successSoft : AppColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: highlight ? AppColors.success : AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            AppIcon(icon, size: 18, color: soft.color!),
            Text(label, style: soft),
            Text(
              value,
              style: AppText.title(
                16,
                color: highlight ? AppColors.success : AppColors.text,
              ),
            ),
            Text(detail, style: soft.copyWith(fontSize: 10.5)),
          ],
        ),
      ),
    );
  }
}

/// Resumen del aporte a la pensión. "Ver más" muestra el detalle.
class _PensionNote extends StatefulWidget {
  const _PensionNote();

  @override
  State<_PensionNote> createState() => _PensionNoteState();
}

class _PensionNoteState extends State<_PensionNote> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconNote(
          _open
              ? 'El 1 % de cada boleta electrónica con tu DNI (hasta '
                    'S/ 700 por boleta) va a tu fondo de pensiones por la '
                    'Ley 32123: lo aporta el Estado, no sale de tu pago. '
                    'Todos los técnicos de CHAMBA emiten boletas '
                    'electrónicas (Nuevo RUS), así que cada servicio suma.'
              : 'El Estado aporta a tu pensión por tus boletas.',
          iconSize: 16,
          spacing: 8,
        ),
        Padding(
          padding: const EdgeInsets.only(left: 24),
          child: AppLink(
            _open ? 'Ver menos' : 'Ver más',
            onTap: () => setState(() => _open = !_open),
          ),
        ),
      ],
    );
  }
}

class _PaidCard extends StatelessWidget {
  const _PaidCard(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) {
    final offer = order.chosen!;
    final receipts = order.breakdown();
    final wallet = order.price - order.paid!;

    return AppCard(
      spacing: 8,
      children: [
        Row(
          spacing: 10,
          children: [
            AppIconBox(order.category.icon),
            Expanded(
              // Si no entran juntos (letra grande), el monto baja.
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                children: [
                  Text(
                    order.title,
                    style: AppText.body(
                      14,
                      weight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                  Text(formatMoney(order.paid!), style: AppText.title(15)),
                ],
              ),
            ),
          ],
        ),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            _Meta(AppIcons.user, offer.technician.name),
            _Meta(AppIcons.clock, formatDay(order.closedAt!)),
            if (order.paymentLabel case final label?)
              _Meta(
                label == PaymentMethod.card.label
                    ? AppIcons.tarjeta
                    : AppIcons.celular,
                label,
              ),
            if (order.stars case final stars?)
              RatingText('$stars', style: AppText.note),
          ],
        ),
        if (order.canRate)
          Align(
            alignment: Alignment.centerLeft,
            child: AppLink(
              'Calificar',
              onTap: () => context.push(AppRoutes.rating(order.id)),
            ),
          ),
        if (wallet > 0)
          _Meta(
            AppIcons.wallet,
            'Usaste ${formatMoney(wallet)} de tu billetera',
            color: AppColors.success,
          ),
        _Receipt('Boleta técnico', receipts.labor),
        _Receipt('Boleta CHAMBA', receipts.fee),
      ],
    );
  }
}

/// Dato corto con su ícono delante.
class _Meta extends StatelessWidget {
  const _Meta(this.icon, this.text, {this.color = AppColors.textSecondary});

  final AppIcons icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        AppIcon(icon, size: 13, color: color),
        Flexible(
          child: Text(text, style: AppText.note.copyWith(color: color)),
        ),
      ],
    );
  }
}

class _Receipt extends StatelessWidget {
  const _Receipt(this.label, this.amount);

  final String label;
  final int amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        spacing: 8,
        children: [
          const AppIcon(
            AppIcons.documento,
            size: 16,
            color: AppColors.textSecondary,
          ),
          Expanded(
            child: Text(
              '$label · ${formatMoney(amount)}',
              style: AppText.body(12.5, weight: FontWeight.w600),
            ),
          ),
          AppLink(
            'PDF',
            size: 12,
            // TODO: abrir la boleta cuando la API entregue el archivo.
            onTap: () => showAppSnack(
              context,
              'Las boletas en PDF estarán listas pronto',
            ),
          ),
        ],
      ),
    );
  }
}
