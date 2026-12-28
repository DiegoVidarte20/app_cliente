import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_link.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/app_tag.dart';
import '../../../core/widgets/icon_note.dart';
import '../../../core/widgets/initials_avatar.dart';
import '../../../core/widgets/notice_box.dart';
import '../../../core/widgets/rating_text.dart';
import '../../request/presentation/widgets/category_grid.dart';
import '../../request/presentation/widgets/photo_preview.dart';
import '../../request/presentation/widgets/step_widgets.dart';
import '../domain/order.dart';
import 'choose_offer.dart';
import 'orders_providers.dart';
import 'widgets/advance_note.dart';
import 'widgets/level_tag.dart';
import 'widgets/offers_countdown.dart';

enum _Sort {
  recommended('Recomendada'),
  price('Mejor precio'),
  arrival('Llega antes');

  const _Sort(this.label);

  final String label;
}

/// Figma: 12 · Ofertas para tu solicitud
class OffersScreen extends ConsumerStatefulWidget {
  const OffersScreen({super.key, required this.order});

  final Order order;

  @override
  ConsumerState<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends ConsumerState<OffersScreen> {
  _Sort _sort = _Sort.recommended;

  Order get _order => widget.order;

  List<Offer> get _sorted {
    final offers = [..._order.offers];
    switch (_sort) {
      case _Sort.recommended:
        break;
      case _Sort.price:
        offers.sort((a, b) => a.price.compareTo(b.price));
      case _Sort.arrival:
        offers.sort((a, b) => a.arrivalMinutes.compareTo(b.arrivalMinutes));
    }
    return offers;
  }

  Future<void> _cancel() async {
    final confirmed = await showConfirmSheet(
      context,
      title: '¿Cancelar la solicitud?',
      message: 'Se cerrarán las ofertas que recibiste. No tiene costo.',
      confirm: 'Sí, cancelar',
    );
    if (!confirmed || !mounted) return;
    ref.read(ordersProvider.notifier).cancel(_order.id);
    showAppSnack(context, 'Solicitud cancelada');
    context.go(AppRoutes.requests);
  }

  @override
  Widget build(BuildContext context) {
    final hasOffers = _order.offers.isNotEmpty;
    final closed = !_order.offersCloseAt.isAfter(DateTime.now());

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppHeader(
              title: 'Ofertas',
              subtitle: _order.title,
              onBack: context.pop,
              trailing: OffersCountdown(
                closesAt: _order.offersCloseAt,
                onClosed: () => setState(() {}),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    GuidePill(_order.category.assistant, switch ((
                      closed,
                      hasOffers,
                    )) {
                      (_, true) when _order.offers.any((o) => o.outdated) =>
                        'Los técnicos están revisando tu cambio.',
                      (false, true) when _order.slot != null =>
                        'La primera es la mejor por precio.',
                      (false, true) =>
                        'La primera es la mejor por precio y llegada.',
                      (false, false) =>
                        'Te aviso cuando llegue la primera oferta.',
                      // Al cerrar se puede elegir entre las que llegaron.
                      (true, true) =>
                        'Ya no llegan más ofertas. Elige la que prefieras.',
                      (true, false) =>
                        'No llegaron ofertas a tiempo. Puedes pedir de nuevo.',
                    }),
                    _RequestCard(order: _order, onCancel: _cancel),
                    if (hasOffers) ...[
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        clipBehavior: Clip.none,
                        child: Row(
                          spacing: 8,
                          children: [
                            for (final sort in _Sort.values)
                              // Programadas llegan todas el mismo día.
                              if (sort != _Sort.arrival || _order.slot == null)
                                AppChip(
                                  sort.label,
                                  selected: sort == _sort,
                                  onTap: () => setState(() => _sort = sort),
                                ),
                          ],
                        ),
                      ),
                      for (final offer in _sorted)
                        _OfferCard(
                          offer: offer,
                          arrival: _order.arrivalOf(offer),
                          // Primero el técnico tiene que revisar el cambio.
                          onChoose: offer.outdated
                              ? null
                              : () => chooseOffer(context, ref, _order, offer),
                          onProfile: () => context.push(
                            AppRoutes.technician(
                              _order.id,
                              offer.technician.id,
                            ),
                          ),
                        ),
                    ],
                    const NoticeBox(
                      'Cada precio incluye la Garantía CHAMBA y las boletas. '
                      'Pagas al terminar, cuando confirmes el trabajo.',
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

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.order, required this.onCancel});

  final Order order;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final pending = order.pendingQuestions.length;
    final photo = order.photos.firstOrNull;

    return AppCard(
      color: AppColors.soft,
      spacing: 9,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'TU SOLICITUD · V${order.version}',
                style: AppText.overline(),
              ),
            ),
            if (order.views > 0)
              Expanded(
                child: Text(
                  '${order.views} técnicos la vieron',
                  textAlign: TextAlign.end,
                  style: AppText.caption.copyWith(fontSize: 11),
                ),
              ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            if (photo != null)
              Semantics(
                button: true,
                label: 'Ver foto',
                child: GestureDetector(
                  onTap: () => showPhotoPreview(context, photo),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(
                      photo.bytes,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                      cacheWidth: 176,
                      excludeFromSemantics: true,
                    ),
                  ),
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  if (order.detail.isNotEmpty)
                    Text(order.detail, style: AppText.body(12, height: 1.4)),
                  Text(
                    '${order.photosLabel} · ${order.whenLabel}',
                    style: AppText.note,
                  ),
                  IconNote(order.address.name, icon: AppIcons.pin),
                ],
              ),
            ),
          ],
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: AppButton(
                label: 'Actualizar',
                icon: AppIcons.lapiz,
                style: AppButtonStyle.secondary,
                small: true,
                onPressed: () =>
                    context.push(AppRoutes.updateRequest(order.id)),
              ),
            ),
            if (order.questions.isNotEmpty)
              Expanded(
                child: AppButton(
                  label: pending == 0 ? 'Preguntas' : 'Preguntas · $pending',
                  icon: AppIcons.pregunta,
                  style: AppButtonStyle.secondary,
                  small: true,
                  onPressed: () => context.push(AppRoutes.questions(order.id)),
                ),
              ),
          ],
        ),
        Center(
          child: Semantics(
            button: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onCancel,
              child: Text(
                'Cancelar solicitud',
                style: AppText.note.copyWith(
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({
    required this.offer,
    required this.arrival,
    required this.onChoose,
    required this.onProfile,
  });

  final Offer offer;
  final String arrival;

  /// Null: todavía no se puede elegir.
  final VoidCallback? onChoose;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final technician = offer.technician;
    final top = offer.recommended;

    return AppCard(
      borderColor: top ? AppColors.brand : AppColors.border,
      borderWidth: top ? 2 : 1,
      spacing: 8,
      children: [
        if (top)
          Row(
            children: [
              const AppTag('RECOMENDADA'),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  arrival,
                  textAlign: TextAlign.end,
                  style: AppText.body(
                    12,
                    weight: FontWeight.w700,
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
        Row(
          spacing: 10,
          children: [
            InitialsAvatar(technician.initials),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Wrap(
                    spacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        technician.name,
                        style: AppText.body(14, weight: FontWeight.w700),
                      ),
                      LevelTag(technician),
                    ],
                  ),
                  RatingText(
                    '${technician.rating} · ${technician.jobs} trabajos'
                    '${top ? '' : ' · $arrival'}',
                    style: AppText.note,
                  ),
                ],
              ),
            ),
            Text(formatMoney(offer.price), style: AppText.title(top ? 18 : 16)),
          ],
        ),
        if (offer.outdated)
          const Align(
            alignment: Alignment.centerLeft,
            child: AppTag('HECHA ANTES DE TU CAMBIO', tone: AppTagTone.warning),
          )
        else if (offer.confirmedVersion case final version?)
          Align(
            alignment: Alignment.centerLeft,
            child: AppTag('CONFIRMADA V$version', tone: AppTagTone.success),
          ),
        if (offer.quote != null) Text(offer.quote!, style: AppText.note),
        if (offer.advance > 0) AdvanceNote(offer),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.centerLeft,
                child: AppLink(
                  '${offer.worksLink} ›',
                  size: 12,
                  onTap: onProfile,
                ),
              ),
            ),
            if (offer.note != null)
              Text(offer.note!, style: AppText.caption.copyWith(fontSize: 11)),
            if (!top)
              AppButton(
                label: 'Elegir',
                style: AppButtonStyle.secondary,
                small: true,
                expand: false,
                onPressed: onChoose,
              ),
          ],
        ),
        if (top)
          AppButton(
            label: 'Elegir a ${technician.firstName}',
            onPressed: onChoose,
          ),
      ],
    );
  }
}
