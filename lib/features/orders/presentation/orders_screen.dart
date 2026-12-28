import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_link.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/app_tag.dart';
import '../../../core/widgets/initials_avatar.dart';
import '../domain/order.dart';
import 'order_status.dart';
import 'orders_providers.dart';

/// Figma: 11 · Mis solicitudes
class OrdersScreen extends ConsumerStatefulWidget {
  const OrdersScreen({super.key});

  @override
  ConsumerState<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends ConsumerState<OrdersScreen> {
  bool _showActive = true;

  @override
  Widget build(BuildContext context) {
    final active = ref.watch(activeOrdersProvider);
    final done =
        ref.watch(ordersProvider).where((o) => !o.stage.isActive).toList()
          ..sort((a, b) => b.closedAt!.compareTo(a.closedAt!));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: 'Mis solicitudes',
              subtitle: '${active.length} en curso',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    AppSegmented<bool>(
                      selected: _showActive,
                      onSelected: (v) => setState(() => _showActive = v),
                      segments: [
                        (
                          value: true,
                          label: 'En curso · ${active.length}',
                          icon: null,
                          color: null,
                        ),
                        (
                          value: false,
                          label: 'Terminadas · ${done.length}',
                          icon: null,
                          color: null,
                        ),
                      ],
                    ),
                    if (_showActive) ...[
                      if (active.isEmpty) const _Empty(),
                      for (final order in active) _ActiveCard(order),
                      if (done.isNotEmpty) ...[
                        Text('TERMINADA HACE POCO', style: AppText.overline()),
                        _DoneCard(done.first),
                      ],
                    ] else
                      for (final order in done) _DoneCard(order),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      children: [
        Text('No tienes solicitudes en curso.', style: AppText.note),
        AppButton(
          label: 'Pedir un servicio',
          onPressed: () => context.push(AppRoutes.newRequest()),
        ),
      ],
    );
  }
}

class _CardHeader extends StatelessWidget {
  const _CardHeader({
    required this.title,
    required this.detail,
    required this.tag,
  });

  final String title;
  final String detail;
  final Widget tag;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(title, style: AppText.body(14, weight: FontWeight.w700)),
              Text(detail, style: AppText.caption),
            ],
          ),
        ),
        tag,
      ],
    );
  }
}

class _ActiveCard extends StatelessWidget {
  const _ActiveCard(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) {
    final status = statusOf(order);

    return AppCard(
      children: [
        _CardHeader(
          title: order.title,
          detail: '${order.category.label} · ${formatAgo(order.createdAt)}',
          tag: AppTag(status.tag, tone: status.tone),
        ),
        if (status.note case final note?) Text(note, style: AppText.note),
        if (order.stage == OrderStage.offers)
          for (final id in order.pendingQuestions) _Question(order, id),
        AppButton(
          label: status.action,
          onPressed: () => context.push(status.route),
        ),
      ],
    );
  }
}

class _Question extends StatelessWidget {
  const _Question(this.order, this.technicianId);

  final Order order;
  final String technicianId;

  @override
  Widget build(BuildContext context) {
    final technician = order.technicianOf(technicianId)!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        spacing: 8,
        children: [
          InitialsAvatar(technician.initials, size: 28),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 1,
              children: [
                Text(
                  '${technician.firstName} te hizo una pregunta',
                  style: AppText.body(12, weight: FontWeight.w700, height: 1.4),
                ),
                Text(
                  '"${order.questions[technicianId]!.last.text}"',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.note,
                ),
              ],
            ),
          ),
          AppLink(
            'Responder',
            size: 12,
            onTap: () => context.push(
              AppRoutes.questions(order.id, technician: technicianId),
            ),
          ),
        ],
      ),
    );
  }
}

class _DoneCard extends StatelessWidget {
  const _DoneCard(this.order);

  final Order order;

  @override
  Widget build(BuildContext context) {
    final cancelled = order.stage == OrderStage.cancelled;

    return AppCard(
      spacing: 8,
      children: [
        _CardHeader(
          title: order.title,
          detail: [
            ?order.chosen?.technician.name,
            formatDay(order.closedAt!),
          ].join(' · '),
          tag: cancelled
              ? const AppTag('CANCELADA', tone: AppTagTone.neutral)
              : const AppTag('TERMINADO', tone: AppTagTone.success),
        ),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: Text(
                cancelled
                    ? order.advance > 0
                          ? 'Adelanto de ${formatMoney(order.advance)} en '
                                'revisión'
                          : 'Sin costo'
                    : 'Pagaste ${formatMoney(order.paid!)} · boleta enviada',
                style: AppText.caption,
              ),
            ),
            if (order.canRate)
              AppLink(
                'Calificar',
                onTap: () => context.push(AppRoutes.rating(order.id)),
              ),
            AppLink(
              'Repetir',
              onTap: () => context.push(
                AppRoutes.newRequest(category: order.category.name),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
