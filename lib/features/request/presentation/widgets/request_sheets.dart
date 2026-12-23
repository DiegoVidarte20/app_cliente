import 'package:flutter/material.dart';

import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_selectable.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../domain/request_draft.dart';

/// Devuelve true para cámara, false para galería y null si se cierra.
Future<bool?> showPhotoSourceSheet(BuildContext context) => showAppSheet(
  context,
  (context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      AppButton(
        label: 'Tomar foto',
        onPressed: () => Navigator.pop(context, true),
      ),
      AppButton(
        label: 'Elegir de la galería',
        style: AppButtonStyle.ghost,
        onPressed: () => Navigator.pop(context, false),
      ),
    ],
  ),
);

/// Día y bloque de la visita, desde mañana y hasta 7 días.
Future<VisitSlot?> showVisitSlotSheet(
  BuildContext context, {
  VisitSlot? initial,
}) => showAppSheet(context, (context) => _VisitSlotForm(initial: initial));

class _VisitSlotForm extends StatefulWidget {
  const _VisitSlotForm({this.initial});

  final VisitSlot? initial;

  @override
  State<_VisitSlotForm> createState() => _VisitSlotFormState();
}

class _VisitSlotFormState extends State<_VisitSlotForm> {
  static final _label = AppText.body(14, weight: FontWeight.w700);

  late DateTime? _day = widget.initial?.day;
  late TimeBlock? _block = widget.initial?.block;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text('Programa la visita', style: AppText.title(19)),
        Text('Día', style: _label),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (var i = 1; i <= 7; i++)
              _dayChip(DateTime(now.year, now.month, now.day + i)),
          ],
        ),
        Text('Bloque', style: _label),
        for (final block in TimeBlock.values)
          AppSelectable(
            onTap: () => setState(() => _block = block),
            selected: block == _block,
            minHeight: 52,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Expanded(child: Text(block.label, style: _label)),
                Text(block.hours, style: AppText.note),
              ],
            ),
          ),
        AppButton(
          label: 'Listo',
          onPressed: _day == null || _block == null
              ? null
              : () => Navigator.pop(context, VisitSlot(_day!, _block!)),
        ),
      ],
    );
  }

  Widget _dayChip(DateTime day) => AppSelectable(
    onTap: () => setState(() => _day = day),
    selected: day == _day,
    radius: 22,
    minHeight: 44,
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
    child: Text(
      VisitSlot.dayLabel(day),
      style: AppText.body(13, weight: FontWeight.w600),
    ),
  );
}
