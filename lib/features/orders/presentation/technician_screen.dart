import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_bottom_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_tag.dart';
import '../../../core/widgets/icon_note.dart';
import '../../../core/widgets/initials_avatar.dart';
import '../../../core/widgets/rating_text.dart';
import '../domain/order.dart';
import '../domain/technician.dart';
import 'choose_offer.dart';
import 'widgets/before_after.dart';
import 'widgets/advance_note.dart';
import 'widgets/level_tag.dart';

/// Figma: 15 · Perfil del técnico
class TechnicianScreen extends ConsumerStatefulWidget {
  const TechnicianScreen({super.key, required this.order, required this.offer});

  final Order order;
  final Offer offer;

  @override
  ConsumerState<TechnicianScreen> createState() => _TechnicianScreenState();
}

class _TechnicianScreenState extends ConsumerState<TechnicianScreen> {
  static final _label = AppText.body(14, weight: FontWeight.w700);

  /// Null: todas.
  String? _trade;

  Technician get _technician => widget.offer.technician;

  void _choose() => chooseOffer(context, ref, widget.order, widget.offer);

  @override
  Widget build(BuildContext context) {
    final t = _technician;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(
              title: t.name,
              subtitle: [...t.trades, ?t.district].join(' · '),
              onBack: context.pop,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    _summary(t),
                    if (t.metrics.isNotEmpty) _metrics(t),
                    if (t.inYourBuilding case final jobs?)
                      AppCard(
                        borderColor: AppColors.lime,
                        borderWidth: 1.5,
                        spacing: 4,
                        children: [
                          Text(
                            jobs.title,
                            style: AppText.body(12, weight: FontWeight.w700),
                          ),
                          Text(jobs.detail, style: AppText.note),
                        ],
                      ),
                    ..._works(t),
                    if (t.reviews.isNotEmpty) ...[
                      Text('Reseñas recientes', style: _label),
                      for (final review in t.reviews) _ReviewCard(review),
                    ],
                    Text(
                      'Las fotos verificadas provienen de servicios cerrados '
                      'en CHAMBA y se publican solo con permiso del cliente, '
                      'sin dirección ni datos del lugar.',
                      style: AppText.note,
                    ),
                  ],
                ),
              ),
            ),
            if (widget.order.stage == OrderStage.offers)
              AppBottomAction(
                children: [
                  if (widget.offer.outdated)
                    IconNote(
                      '${t.firstName} está revisando tu cambio. Podrás '
                      'elegirlo cuando confirme su precio.',
                      icon: AppIcons.clock,
                    ),
                  if (widget.offer.advance > 0) AdvanceNote(widget.offer),
                  AppButton(
                    label:
                        'Elegir a ${t.firstName} por '
                        '${formatMoney(widget.offer.price)}',
                    onPressed: widget.offer.outdated ? null : _choose,
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _summary(Technician t) => AppCard(
    children: [
      Row(
        spacing: 12,
        children: [
          InitialsAvatar(t.initials, size: 60),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    LevelTag(t),
                    for (final check in t.verifications)
                      AppTag(check.toUpperCase(), tone: AppTagTone.success),
                  ],
                ),
                RatingText(
                  [
                    t.rating,
                    if (t.reviews.isNotEmpty) '${t.reviews.length} reseñas',
                    '${t.jobs} trabajos en CHAMBA',
                  ].join(' · '),
                  style: _label.copyWith(height: 1.4),
                ),
                if (t.about != null) Text(t.about!, style: AppText.note),
              ],
            ),
          ),
        ],
      ),
    ],
  );

  Widget _metrics(Technician t) {
    // Altura fija por línea: así las tarjetas quedan iguales aunque un texto
    // largo se achique para entrar.
    Widget line(String text, TextStyle style, double height) => SizedBox(
      height: MediaQuery.textScalerOf(context).scale(height),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(text, style: style),
      ),
    );

    return Row(
      spacing: 8,
      children: [
        for (final metric in t.metrics)
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  line(
                    metric.label,
                    AppText.body(
                      11,
                      weight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                    15,
                  ),
                  line(metric.value, AppText.title(16), 20),
                ],
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _works(Technician t) {
    final works = t.works.where((w) => _trade == null || w.trade == _trade);

    return [
      Text.rich(
        TextSpan(
          text: 'Trabajos con foto',
          style: _label,
          children: [
            if (t.verifiedJobs > 0)
              TextSpan(
                text: ' (${t.verifiedJobs} verificados por CHAMBA)',
                style: AppText.caption,
              ),
          ],
        ),
      ),
      if (t.works.isNotEmpty && t.trades.length > 1)
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final trade in [null, ...t.trades])
              AppChip(
                trade ?? 'Todas',
                small: true,
                selected: trade == _trade,
                onTap: () => setState(() => _trade = trade),
              ),
          ],
        ),
      if (works.isEmpty)
        Text('Aún no hay fotos para mostrar.', style: AppText.note),
      for (final work in works)
        _SmallCard(
          spacing: 8,
          children: [
            const BeforeAfter(),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        work.title,
                        style: AppText.body(12, weight: FontWeight.w700),
                      ),
                      Text(
                        '${work.trade} · ${work.detail}',
                        style: AppText.caption,
                      ),
                    ],
                  ),
                ),
                const AppTag('VERIFICADO', tone: AppTagTone.success),
              ],
            ),
          ],
        ),
    ];
  }
}

class _SmallCard extends StatelessWidget {
  const _SmallCard({required this.children, required this.spacing});

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: spacing,
        children: children,
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard(this.review);

  final TechnicianReview review;

  @override
  Widget build(BuildContext context) {
    return _SmallCard(
      spacing: 6,
      children: [
        Row(
          spacing: 8,
          children: [
            Semantics(
              label: '${review.stars} de 5 estrellas',
              child: Row(
                children: [
                  for (var i = 0; i < review.stars; i++)
                    const Icon(Icons.star, size: 13, color: AppColors.orange),
                ],
              ),
            ),
            Expanded(
              child: Text(
                review.author,
                textAlign: TextAlign.end,
                style: AppText.caption,
              ),
            ),
          ],
        ),
        Text(review.text, style: AppText.body(12, height: 1.4)),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final tag in review.tags)
              AppTag(tag, tone: AppTagTone.neutral),
          ],
        ),
      ],
    );
  }
}
