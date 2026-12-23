import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_bottom_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/app_text_area.dart';
import '../../../core/widgets/notice_box.dart';
import '../../request/domain/request_draft.dart';
import '../../request/presentation/widgets/photo_grid.dart';
import '../../request/presentation/widgets/pick_photo.dart';
import '../../request/presentation/widgets/request_sheets.dart';
import '../domain/contact_guard.dart';
import '../domain/order.dart';
import 'orders_providers.dart';

/// Figma: 13 · Actualizar solicitud
class UpdateRequestScreen extends ConsumerStatefulWidget {
  const UpdateRequestScreen({super.key, required this.order});

  final Order order;

  @override
  ConsumerState<UpdateRequestScreen> createState() =>
      _UpdateRequestScreenState();
}

class _UpdateRequestScreenState extends ConsumerState<UpdateRequestScreen> {
  static final _label = AppText.body(14, weight: FontWeight.w700);

  late final _detail = TextEditingController(text: widget.order.detail);
  final _clarification = TextEditingController();
  late List<RequestPhoto> _photos = widget.order.photos;
  late VisitSlot? _slot = widget.order.slot;

  bool get _sharesContact =>
      sharesContact(_clarification.text) || sharesContact(_detail.text);

  bool get _hasChanges =>
      _clarification.text.trim().isNotEmpty ||
      _detail.text.trim() != widget.order.detail ||
      !identical(_photos, widget.order.photos) ||
      !identical(_slot, widget.order.slot);

  @override
  void dispose() {
    _detail.dispose();
    _clarification.dispose();
    super.dispose();
  }

  Future<void> _addPhoto() async {
    final photo = await pickPhoto(context, ref);
    if (photo != null && mounted) {
      setState(() => _photos = [..._photos, photo]);
    }
  }

  Future<void> _pickSlot() async {
    final slot = await showVisitSlotSheet(context, initial: _slot);
    if (slot != null && mounted) setState(() => _slot = slot);
  }

  void _publish() {
    ref
        .read(ordersProvider.notifier)
        .updateRequest(
          widget.order.id,
          detail: _detail.text.trim(),
          clarification: _clarification.text.trim(),
          photos: _photos,
          slot: _slot,
        );
    showAppSnack(context, 'Solicitud actualizada');
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(
              title: 'Actualizar solicitud',
              subtitle: order.title,
              onBack: context.pop,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    const NoticeBox(
                      'Las ofertas actuales se mantienen; los técnicos verán '
                      'el cambio.',
                    ),
                    if (order.pendingQuestions.isNotEmpty)
                      AppCard(
                        borderColor: AppColors.onBrandSoft,
                        spacing: 4,
                        children: [
                          Text(
                            'TE PREGUNTARON',
                            style: AppText.overline(color: AppColors.brand),
                          ),
                          for (final id in order.pendingQuestions)
                            Text(
                              '${order.technicianOf(id)!.firstName}: '
                              '${order.questions[id]!.last.text}',
                              style: AppText.body(12, height: 1.4),
                            ),
                        ],
                      ),
                    AppTextArea(
                      controller: _clarification,
                      label: 'Aclaración para todos',
                      hint: 'Responde aquí y lo verán todos los técnicos…',
                      onChanged: (_) => setState(() {}),
                    ),
                    AppTextArea(
                      controller: _detail,
                      label: 'Detalle de la solicitud',
                      hint: 'Cuéntanos qué pasa…',
                      onChanged: (_) => setState(() {}),
                    ),
                    Text('Fotos', style: _label),
                    PhotoGrid(
                      photos: _photos,
                      height: 76,
                      onAdd: _addPhoto,
                      onRemove: (photo) => setState(
                        () => _photos = _photos
                            .where((p) => !identical(p, photo))
                            .toList(),
                      ),
                    ),
                    Text('¿Para cuándo?', style: _label),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        AppChip(
                          'Lo antes posible',
                          selected: _slot == null,
                          onTap: () => setState(() => _slot = null),
                        ),
                        AppChip(
                          _slot?.label ?? 'Elegir día y bloque',
                          selected: _slot != null,
                          onTap: _pickSlot,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            AppBottomAction(
              children: [
                if (_sharesContact)
                  Text(
                    contactWarning,
                    textAlign: TextAlign.center,
                    style: AppText.note.copyWith(color: AppColors.error),
                  ),
                AppButton(
                  label: 'Publicar actualización',
                  onPressed: _hasChanges && !_sharesContact ? _publish : null,
                ),
                AppButton(
                  label: 'Descartar',
                  style: AppButtonStyle.ghost,
                  small: true,
                  onPressed: context.pop,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
