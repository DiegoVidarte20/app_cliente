import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_bottom_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_chip.dart';
import '../../../core/widgets/app_error_text.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/app_text_area.dart';
import '../../../core/widgets/notice_box.dart';
import '../../request/domain/request_draft.dart';
import '../../request/presentation/widgets/photo_grid.dart';
import '../../request/presentation/widgets/pick_photo.dart';
import '../domain/order.dart';
import '../domain/order_exception.dart';
import 'orders_providers.dart';

/// Figma: 19 · Abrir disputa
class DisputeScreen extends ConsumerStatefulWidget {
  const DisputeScreen({super.key, required this.order});

  final Order order;

  @override
  ConsumerState<DisputeScreen> createState() => _DisputeScreenState();
}

class _DisputeScreenState extends ConsumerState<DisputeScreen> {
  static const _reasons = [
    'Trabajo incompleto',
    'Volvió a fallar',
    'Dañó algo',
    'Cobro distinto',
  ];
  static const _next = [
    ('Revisamos', 'Fotos y chat del servicio'),
    ('Te llamamos', 'A ti y al técnico, en menos de 2 h'),
    ('Resolvemos', 'Retrabajo gratis o devolución'),
  ];
  static final _label = AppText.body(14, weight: FontWeight.w700);

  final _detail = TextEditingController();
  String? _reason;
  List<RequestPhoto> _photos = const [];
  bool _sending = false;
  String? _error;

  @override
  void dispose() {
    _detail.dispose();
    super.dispose();
  }

  Future<void> _addPhoto() async {
    final photo = await pickPhoto(context, ref);
    if (photo != null && mounted) {
      setState(() => _photos = [..._photos, photo]);
    }
  }

  Future<void> _send() async {
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref
          .read(ordersProvider.notifier)
          .dispute(
            widget.order.id,
            reason: _reason!,
            detail: _detail.text.trim(),
            photos: _photos,
          );
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = orderErrorText(e);
      });
      return;
    }
    if (!mounted) return;
    showAppSnack(context, 'Disputa enviada. Te llamaremos en menos de 2 h.');
    context.go(AppRoutes.requests);
  }

  void _back() {
    if (!_sending) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final ready = _reason != null && _detail.text.trim().isNotEmpty;

    return PopScope(
      canPop: !_sending,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              AppHeader(
                title: 'Abrir una disputa',
                subtitle: 'Respondemos en menos de 2 h',
                onBack: _back,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      const NoticeBox(
                        'No pagas hasta que se resuelva. La Garantía CHAMBA te '
                        'cubre.',
                      ),
                      Text('¿Qué pasó?', style: _label),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final reason in _reasons)
                            AppChip(
                              reason,
                              selected: reason == _reason,
                              onTap: () => setState(() => _reason = reason),
                            ),
                        ],
                      ),
                      AppTextArea(
                        controller: _detail,
                        label: 'Cuéntanos qué pasó',
                        hint: 'Cuéntanos con detalle…',
                        onChanged: (_) => setState(() {}),
                      ),
                      if (_photos.isEmpty)
                        SizedBox(
                          height: 64,
                          child: AddPhotoButton(
                            label: 'Añadir foto',
                            onTap: _addPhoto,
                          ),
                        )
                      else
                        PhotoGrid(
                          photos: _photos,
                          onAdd: _addPhoto,
                          onRemove: (photo) => setState(
                            () => _photos = _photos
                                .where((p) => !identical(p, photo))
                                .toList(),
                          ),
                        ),
                      Text('¿Qué pasa después?', style: _label),
                      for (final (i, (title, detail)) in _next.indexed)
                        _NextStep(number: i + 1, title: title, detail: detail),
                    ],
                  ),
                ),
              ),
              AppBottomAction(
                children: [
                  if (_error case final error?) AppErrorText(error),
                  AppButton(
                    label: 'Enviar disputa',
                    loading: _sending,
                    onPressed: ready ? _send : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NextStep extends StatelessWidget {
  const _NextStep({
    required this.number,
    required this.title,
    required this.detail,
  });

  final int number;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 10,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.lime,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$number',
            textScaler: TextScaler.noScaling,
            style: AppText.title(12),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 1,
            children: [
              Text(title, style: AppText.body(13, weight: FontWeight.w700)),
              Text(detail, style: AppText.note),
            ],
          ),
        ),
      ],
    );
  }
}
