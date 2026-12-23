import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../domain/order.dart';
import 'orders_providers.dart';
import 'service_screen.dart';
import 'widgets/conversation.dart';

/// Figma: 17 · Chat con el técnico
class ChatScreen extends ConsumerWidget {
  const ChatScreen({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offer = order.chosen;
    if (offer == null) return const Scaffold();
    final technician = offer.technician;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(
              title: technician.name,
              subtitle: switch (order.stage) {
                OrderStage.assigned => 'Va el ${order.whenLabel}',
                OrderStage.onTheWay =>
                  'En camino · llega en ${offer.arrivalMinutes} min',
                OrderStage.arrived => 'En tu puerta',
                OrderStage.working => 'Trabajando',
                _ => 'Servicio terminado',
              },
              onBack: context.pop,
              trailing: AppIconButton(
                icon: AppIcons.phone,
                tooltip: 'Llamar a ${technician.firstName}',
                onPressed: () => showCallSoon(context),
              ),
            ),
            Expanded(
              child: Conversation(
                messages: order.chat,
                emptyText: 'Escríbele a ${technician.firstName}',
                hint: 'Escribe…',
                quickReplies: const [
                  'Estoy en casa',
                  'Toca el timbre 502',
                  'Llega con cuidado',
                ],
                onSend: (text) => ref
                    .read(ordersProvider.notifier)
                    .sendMessage(order.id, text),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
