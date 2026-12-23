import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_link.dart';
import '../../../../core/widgets/app_selectable.dart';
import '../../../../core/widgets/icon_note.dart';
import '../../domain/request_draft.dart';
import 'category_grid.dart';

/// Figma: 10 · Paso 5 Cuándo y dónde
class ReviewStep extends StatelessWidget {
  const ReviewStep({
    super.key,
    required this.draft,
    required this.onEdit,
    required this.onSoonest,
    required this.onSchedule,
    required this.onChangeAddress,
  });

  final RequestDraft draft;
  final VoidCallback onEdit;
  final VoidCallback onSoonest;
  final VoidCallback onSchedule;
  final VoidCallback onChangeAddress;

  static final _label = AppText.body(14, weight: FontWeight.w700);

  String get _extras {
    final photos = switch (draft.photos.length) {
      0 => 'Sin fotos',
      1 => '1 foto',
      final n => '$n fotos',
    };
    return draft.detail.isEmpty ? photos : '$photos · "${draft.detail}"';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        _summary(),
        Text('¿Para cuándo?', style: _label),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Expanded(
                child: _WhenOption(
                  title: 'Lo antes posible',
                  detail: 'ofertas en 15 min',
                  selected: !draft.scheduled,
                  onTap: onSoonest,
                ),
              ),
              Expanded(
                child: _WhenOption(
                  title: 'Programar',
                  detail: draft.slot?.label ?? 'elige día y bloque',
                  selected: draft.scheduled,
                  onTap: onSchedule,
                ),
              ),
            ],
          ),
        ),
        Text('¿Dónde?', style: _label),
        _address(),
      ],
    );
  }

  Widget _summary() => AppCard(
    children: [
      Row(
        children: [
          Expanded(child: Text('TU SOLICITUD', style: AppText.overline())),
          AppLink('Editar', onTap: onEdit),
        ],
      ),
      Row(
        spacing: 10,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.lime,
              borderRadius: BorderRadius.circular(10),
            ),
            child: AppIcon(draft.category!.icon, size: 18),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  '${draft.category!.label} · ${draft.firstAnswer} · '
                  '${draft.secondAnswer}',
                  style: _label.copyWith(height: 1.4),
                ),
                Text(
                  _extras,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.note,
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );

  Widget _address() => AppCard(
    spacing: 8,
    children: [
      Row(
        spacing: 10,
        children: [
          const AppIcon(AppIcons.pin, size: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  draft.address!.name,
                  style: AppText.body(13, weight: FontWeight.w700, height: 1.4),
                ),
                Text(draft.address!.street, style: AppText.note),
              ],
            ),
          ),
          AppLink('Cambiar', onTap: onChangeAddress),
        ],
      ),
      const IconNote('La dirección exacta solo la ve el técnico que elijas'),
    ],
  );
}

class _WhenOption extends StatelessWidget {
  const _WhenOption({
    required this.title,
    required this.detail,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppSelectable(
      onTap: onTap,
      selected: selected,
      minHeight: 58,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 2,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppText.body(14, weight: FontWeight.w700),
          ),
          Text(
            detail,
            textAlign: TextAlign.center,
            style: AppText.caption.copyWith(fontSize: 11.5),
          ),
        ],
      ),
    );
  }
}
