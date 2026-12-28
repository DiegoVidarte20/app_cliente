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
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/assistant_avatar.dart';
import '../../../core/widgets/icon_note.dart';
import '../../orders/presentation/orders_providers.dart';
import '../../profile/domain/address.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../profile/presentation/widgets/profile_sheets.dart';
import '../../request/domain/request_draft.dart';
import '../../request/presentation/widgets/request_sheets.dart';
import '../domain/home_models.dart';
import 'home_providers.dart';

/// Figma: 05 · Asistente (Rosita)
class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key, required this.assistant});

  final Assistant assistant;

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  VisitSlot _slot = VisitSlot.next();
  late Address _address = ref.read(profileProvider).mainAddress;

  Future<void> _pickSlot() async {
    final slot = await showVisitSlotSheet(context, initial: _slot);
    if (slot != null && mounted) setState(() => _slot = slot);
  }

  Future<void> _pickAddress() async {
    final address = await showAddressPicker(context, selectedId: _address.id);
    if (address != null && mounted) setState(() => _address = address);
  }

  void _reserve(AssistantOffer offer) {
    final id = ref
        .read(ordersProvider.notifier)
        .reserve(
          category: offer.category,
          title: offer.title,
          fixedPrice: (
            campaignId: offer.id,
            price: offer.price,
            labor: offer.labor,
          ),
          slot: _slot,
          address: _address,
        );
    context.go(AppRoutes.service(id));
  }

  @override
  Widget build(BuildContext context) {
    final assistant = widget.assistant;
    final offer = ref.watch(homeSummaryProvider).offerOf(assistant);
    final name = ref.watch(profileProvider).displayName;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: assistant.label,
              subtitle: offer?.topic,
              onBack: context.pop,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    if (offer != null) ...[
                      _Message('Hola, $name. ${offer.message}'),
                      _Offer(
                        offer: offer,
                        slot: _slot,
                        address: _address,
                        onReserve: () => _reserve(offer),
                      ),
                      _QuickReplies(
                        offer: offer,
                        onOtherDate: _pickSlot,
                        onOtherAddress: _pickAddress,
                      ),
                    ] else
                      _Message(
                        'Hola, $name. Por ahora no tengo ofertas. Te aviso '
                        'cuando haya una.',
                      ),
                    IconNote(
                      '${assistant.label} te avisa de ofertas y te guía. Las '
                      'dudas técnicas las responden los técnicos reales.',
                      iconSize: 14,
                    ),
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

class _Message extends StatelessWidget {
  const _Message(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 40),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: const BoxDecoration(
          color: AppColors.soft,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
          ),
        ),
        child: Text.rich(
          TextSpan(
            children: [
              for (final (i, part) in text.split('*').indexed)
                TextSpan(
                  text: part,
                  style: i.isOdd
                      ? const TextStyle(fontWeight: FontWeight.w700)
                      : null,
                ),
            ],
          ),
          style: AppText.body(14, height: 1.4),
        ),
      ),
    );
  }
}

class _Offer extends StatelessWidget {
  const _Offer({
    required this.offer,
    required this.slot,
    required this.address,
    required this.onReserve,
  });

  final AssistantOffer offer;
  final VisitSlot slot;
  final Address address;
  final VoidCallback onReserve;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Expanded(
              child: Text(
                offer.title,
                style: AppText.body(14, weight: FontWeight.w700, height: 1.4),
              ),
            ),
            Text(formatSoles(offer.price), style: AppText.title(22)),
          ],
        ),
        Text(offer.detail, style: AppText.note),
        IconNote(slot.fullLabel, icon: AppIcons.clock, iconSize: 15),
        IconNote(address.name, icon: AppIcons.pin, iconSize: 15),
        AppButton(label: 'Reservar', small: true, onPressed: onReserve),
      ],
    );
  }
}

class _QuickReplies extends StatelessWidget {
  const _QuickReplies({
    required this.offer,
    required this.onOtherDate,
    required this.onOtherAddress,
  });

  final AssistantOffer offer;
  final VoidCallback onOtherDate;
  final VoidCallback onOtherAddress;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.end,
      spacing: 8,
      runSpacing: 8,
      children: [
        _Reply('Ver otra fecha', onTap: onOtherDate),
        _Reply('Cambiar dirección', onTap: onOtherAddress),
        if (offer.repeatLabel case final label?)
          _Reply(
            label,
            onTap: () => context.push(
              AppRoutes.newRequest(category: offer.category.name),
            ),
          ),
        _Reply('No, gracias', onTap: context.pop),
      ],
    );
  }
}

class _Reply extends StatelessWidget {
  const _Reply(this.label, {required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: Material(
        color: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: const StadiumBorder(
          side: BorderSide(color: AppColors.onBrandSoft, width: 1.5),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14.5,
              vertical: 9.5,
            ),
            child: Text(
              label,
              style: AppText.body(12.5, weight: FontWeight.w700),
            ),
          ),
        ),
      ),
    );
  }
}
