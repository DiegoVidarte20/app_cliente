import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_link.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/app_tag.dart';
import '../../../core/widgets/icon_note.dart';
import '../../../core/widgets/initials_avatar.dart';
import '../../../core/widgets/rating_text.dart';
import '../domain/order.dart';
import 'orders_providers.dart';
import 'widgets/extra_card.dart';
import 'widgets/searching_technician.dart';
import 'widgets/service_map.dart';

/// Figma: 16 · Servicio en curso
class ServiceScreen extends ConsumerWidget {
  const ServiceScreen({super.key, required this.order});

  final Order order;

  void _simulate(BuildContext context, WidgetRef ref) {
    ref.read(ordersProvider.notifier).simulateNextStage(order.id);
    if (order.stage == OrderStage.working) {
      context.push(AppRoutes.payment(order.id));
    }
  }

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final name = order.chosen?.technician.firstName;
    final late = order.stageTimes.containsKey(OrderStage.onTheWay);
    final confirmed = await showConfirmSheet(
      context,
      title: name == null ? '¿Cancelar la reserva?' : '¿Cancelar el servicio?',
      message: name == null
          ? 'Dejaremos de buscar técnico. No tiene costo.'
          : [
              'Le avisaremos a $name que ya no venga.',
              if (late)
                'Como ya salió, la cancelación queda anotada en tu perfil.',
              if (order.advance > 0)
                'Revisaremos la devolución de tu adelanto de '
                    '${formatMoney(order.advance)}.',
            ].join(' '),
      confirm: 'Sí, cancelar',
    );
    if (!confirmed || !context.mounted) return;
    ref.read(ordersProvider.notifier).cancel(order.id);
    showAppSnack(
      context,
      name == null ? 'Reserva cancelada' : 'Servicio cancelado',
    );
    context.go(AppRoutes.requests);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offer = order.chosen;
    if (offer == null) {
      return SearchingTechnician(
        order: order,
        onCancel: () => _cancel(context, ref),
      );
    }

    final technician = offer.technician;
    final name = technician.firstName;
    final top = MediaQuery.viewPaddingOf(context).top;
    final beforeWork = switch (order.stage) {
      OrderStage.assigned || OrderStage.onTheWay || OrderStage.arrived => true,
      _ => false,
    };

    return Scaffold(
      backgroundColor: AppColors.map,
      body: Column(
        children: [
          SizedBox(
            // En pantallas chicas el mapa cede espacio a la información.
            height: (MediaQuery.sizeOf(context).height / 3).clamp(150, 280),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ServiceMap(initials: technician.initials),
                Positioned(
                  left: 14,
                  top: top + 14,
                  child: AppIconButton(
                    icon: AppIcons.back,
                    tooltip: 'Volver',
                    onPressed: context.pop,
                  ),
                ),
                if (order.stage == OrderStage.onTheWay)
                  Positioned(
                    right: 14,
                    top: top + 26,
                    child: const AppTag(
                      'EN VIVO',
                      tone: AppTagTone.success,
                      dot: true,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              clipBehavior: Clip.antiAlias,
              decoration: const BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 14,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(switch (order.stage) {
                                OrderStage.assigned =>
                                  '$name va el ${order.whenLabel}',
                                OrderStage.onTheWay =>
                                  '$name llega en ${offer.arrivalMinutes} min',
                                OrderStage.arrived => '$name está en tu puerta',
                                OrderStage.working => '$name está trabajando',
                                OrderStage.disputed =>
                                  'Estamos revisando tu caso',
                                _ => '$name terminó',
                              }, style: AppText.title(20, height: 1.2)),
                              Text(
                                '${order.title} · ${formatMoney(order.price)}',
                                style: AppText.note,
                              ),
                              IconNote(
                                order.address.name,
                                icon: AppIcons.pin,
                              ),
                            ],
                          ),
                          for (final extra in order.extras)
                            if (extra.status != ExtraStatus.pending)
                              IconNote(
                                extra.status == ExtraStatus.approved
                                    ? 'Ampliación aprobada: ${extra.concept}, '
                                          '+ ${formatMoney(extra.price)}'
                                    : 'Ampliación rechazada: el precio no '
                                          'cambia',
                              ),
                          if (order.pendingExtra case final extra?)
                            ExtraCard(order: order, extra: extra),
                          if (beforeWork) _ArrivalCode(order.arrivalCode!),
                          _technician(context),
                          _Timeline(order: order),
                          if (order.stage == OrderStage.finished)
                            AppButton(
                              label: 'Revisar y pagar',
                              onPressed: () =>
                                  context.push(AppRoutes.payment(order.id)),
                            ),
                          // Solo en desarrollo: hace de Chamba Pro.
                          if (kDebugMode &&
                              order.pendingExtra == null &&
                              (beforeWork ||
                                  order.stage == OrderStage.working)) ...[
                            Center(
                              child: AppLink(
                                'Simular siguiente paso ›',
                                size: 12,
                                onTap: () => _simulate(context, ref),
                              ),
                            ),
                            if (order.stage == OrderStage.working &&
                                order.extras.isEmpty)
                              Center(
                                child: AppLink(
                                  'Simular ampliación ›',
                                  size: 12,
                                  onTap: () => ref
                                      .read(ordersProvider.notifier)
                                      .simulateExtra(order.id),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Garantía CHAMBA activa',
                            style: AppText.caption,
                          ),
                        ),
                        if (beforeWork)
                          AppButton(
                            label: 'Cancelar',
                            style: AppButtonStyle.ghost,
                            small: true,
                            expand: false,
                            onPressed: () => _cancel(context, ref),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _technician(BuildContext context) {
    final technician = order.chosen!.technician;

    return Row(
      spacing: 10,
      children: [
        InitialsAvatar(technician.initials, size: 42),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                '${technician.name} · ${technician.trades.first}'
                '${technician.isNew ? '' : ' ${technician.level.label}'}',
                style: AppText.body(13, weight: FontWeight.w700, height: 1.4),
              ),
              RatingText(
                technician.rating,
                before: [
                  for (final v in technician.verifications) '$v · ',
                ].join(),
                style: AppText.note,
              ),
            ],
          ),
        ),
        AppIconButton(
          icon: AppIcons.chat,
          tooltip: 'Escribir a ${technician.firstName}',
          onPressed: () => context.push(AppRoutes.chat(order.id)),
        ),
        AppIconButton(
          icon: AppIcons.phone,
          tooltip: 'Llamar a ${technician.firstName}',
          onPressed: () => showCallSoon(context),
        ),
      ],
    );
  }
}

// TODO: llamar cuando la API entregue un número intermediario.
void showCallSoon(BuildContext context) =>
    showAppSnack(context, 'Las llamadas estarán listas pronto');

class _ArrivalCode extends StatelessWidget {
  const _ArrivalCode(this.code);

  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.brand,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        spacing: 10,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  'CÓDIGO DE LLEGADA',
                  style: AppText.overline(
                    color: AppColors.onBrandSoft,
                  ).copyWith(fontSize: 10.5),
                ),
                Text(
                  'Díselo en la puerta',
                  style: AppText.caption.copyWith(color: AppColors.onBrandSoft),
                ),
              ],
            ),
          ),
          Text(
            code,
            style: AppText.title(
              30,
              color: AppColors.onBrand,
              letterSpacing: 3,
            ),
          ),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final times = order.stageTimes;
    final eta = times[OrderStage.onTheWay]?.add(
      Duration(minutes: order.chosen!.arrivalMinutes),
    );
    const steps = [
      (OrderStage.assigned, 'Asignado'),
      (OrderStage.onTheWay, 'En camino'),
      (OrderStage.arrived, 'Llegó'),
      (OrderStage.working, 'En trabajo'),
    ];

    return Column(
      spacing: 10,
      children: [
        for (final (stage, label) in steps)
          _step(
            label,
            done: times.containsKey(stage),
            current: stage == order.stage,
            time: switch (times[stage]) {
              final time? => formatTime(time),
              null when stage == OrderStage.arrived && eta != null =>
                '~${formatTime(eta)}',
              null => '',
            },
          ),
      ],
    );
  }

  Widget _step(
    String label, {
    required bool done,
    required bool current,
    required String time,
  }) => Row(
    spacing: 10,
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: done ? AppColors.brand : AppColors.card,
          shape: BoxShape.circle,
          border: current
              ? Border.all(color: AppColors.onBrandSoft, width: 3)
              : done
              ? null
              : Border.all(color: AppColors.textSecondary, width: 1.5),
        ),
      ),
      Expanded(
        child: Text(
          label,
          style: AppText.body(
            13,
            weight: current ? FontWeight.w700 : FontWeight.w600,
            color: done ? AppColors.text : AppColors.textSecondary,
          ),
        ),
      ),
      Text(time, style: AppText.caption),
    ],
  );
}
