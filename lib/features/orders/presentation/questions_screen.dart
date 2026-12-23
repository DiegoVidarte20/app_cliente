import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_header.dart';
import '../domain/contact_guard.dart';
import '../domain/order.dart';
import 'orders_providers.dart';
import 'widgets/conversation.dart';

/// Figma: 14 · Preguntas de técnicos
class QuestionsScreen extends ConsumerStatefulWidget {
  const QuestionsScreen({super.key, required this.order, this.technicianId});

  final Order order;

  /// Conversación que se abre primero.
  final String? technicianId;

  @override
  ConsumerState<QuestionsScreen> createState() => _QuestionsScreenState();
}

class _QuestionsScreenState extends ConsumerState<QuestionsScreen> {
  late String _selected =
      widget.order.questions.containsKey(widget.technicianId)
      ? widget.technicianId!
      : widget.order.questions.keys.first;

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final offer = order.offerOf(_selected);
    final name = order.technicianOf(_selected)!.firstName;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(
              title: 'Preguntas',
              subtitle: offer == null
                  ? '$name · aún no cotiza'
                  : '$name · ofertó ${formatMoney(offer.price)}',
              onBack: context.pop,
              trailing: AppButton(
                label: 'Ver ofertas',
                style: AppButtonStyle.secondary,
                small: true,
                expand: false,
                onPressed: () => context.go(AppRoutes.offers(order.id)),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                child: Row(
                  spacing: 8,
                  children: [
                    for (final id in order.questions.keys)
                      AppChip(
                        order.technicianOf(id)!.firstName +
                            (order.pendingQuestions.contains(id) ? ' · 1' : ''),
                        selected: id == _selected,
                        onTap: () => setState(() => _selected = id),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Conversation(
                key: ValueKey(_selected),
                messages: order.questions[_selected]!,
                emptyText: '$name todavía no te ha preguntado nada.',
                hint: 'Responde a $name…',
                quickReplies: const ['Te mando otra foto', 'No estoy seguro'],
                onSend: (text) => ref
                    .read(ordersProvider.notifier)
                    .answer(order.id, _selected, text),
                errorOf: (text) => sharesContact(text) ? contactWarning : null,
                footnote:
                    'Sin teléfonos ni fotos aquí: lo técnico va en la '
                    'solicitud.',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
