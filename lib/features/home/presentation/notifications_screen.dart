import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/assistant_avatar.dart';
import '../../orders/domain/order.dart';
import '../../orders/presentation/order_status.dart';
import '../../orders/presentation/orders_providers.dart';
import '../domain/home_models.dart';
import 'notifications_providers.dart';

/// Figma: 04 · Notificaciones
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(notificationsProvider);
    final today = all.where((n) => n.isToday).toList();
    final before = all.where((n) => !n.isToday).toList();

    Widget item(AppNotification n) => _NotificationItem(
      notification: n,
      onTap: () {
        ref.read(notificationsProvider.notifier).markRead(n.id);
        if (n.assistant case final assistant?) {
          context.push(AppRoutes.assistant(assistant.name));
          return;
        }
        final order = ref.read(orderProvider(n.orderId ?? ''));
        if (order == null) return;
        // Se abre según cómo está ahora, no según cuándo llegó el aviso.
        if (n.technicianId != null && order.stage == OrderStage.offers) {
          context.push(
            AppRoutes.questions(order.id, technician: n.technicianId),
          );
        } else {
          openOrder(context, order);
        }
      },
    );

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(title: 'Notificaciones', onBack: context.pop),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 8,
                  children: [
                    if (today.isNotEmpty)
                      Text('HOY', style: AppText.overline()),
                    ...today.map(item),
                    if (before.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: Text('ANTES', style: AppText.overline()),
                      ),
                    ...before.map(item),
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

class _NotificationItem extends StatelessWidget {
  const _NotificationItem({required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final n = notification;

    return Material(
      color: n.unread ? AppColors.lime : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              if (n.assistant case final assistant?)
                AssistantAvatar(assistant, size: 40)
              else
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.successSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const AppIcon(
                    AppIcons.shield,
                    size: 20,
                    color: AppColors.success,
                  ),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Row(
                      spacing: 8,
                      children: [
                        Expanded(
                          child: Text(
                            n.title,
                            style: AppText.body(14, weight: FontWeight.w700),
                          ),
                        ),
                        if (n.unread)
                          Semantics(
                            label: 'Sin leer',
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.brand,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                    Text(
                      n.body,
                      style: AppText.body(
                        12,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    Text(formatAgo(n.createdAt), style: AppText.note),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
