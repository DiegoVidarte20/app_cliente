import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_bottom_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/app_tag.dart';
import '../../../core/widgets/app_text_area.dart';
import '../../../core/widgets/assistant_avatar.dart';
import '../../../core/widgets/notice_box.dart';
import '../../orders/domain/contact_guard.dart';
import '../../orders/presentation/orders_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../profile/presentation/widgets/profile_sheets.dart';
import '../domain/request_draft.dart';
import '../domain/request_repository.dart';
import '../domain/service_category.dart';
import 'request_providers.dart';
import 'widgets/category_grid.dart';
import 'widgets/photo_grid.dart';
import 'widgets/pick_photo.dart';
import 'widgets/request_sheets.dart';
import 'widgets/review_step.dart';
import 'widgets/step_widgets.dart';

/// Figma: 06 a 10 · Nueva solicitud, una pregunta por paso.
class NewRequestScreen extends ConsumerStatefulWidget {
  const NewRequestScreen({super.key, this.category, this.schedule = false});

  /// Si ya viene elegida, empieza en el paso 2.
  final ServiceCategory? category;
  final bool schedule;

  @override
  ConsumerState<NewRequestScreen> createState() => _NewRequestScreenState();
}

class _NewRequestScreenState extends ConsumerState<NewRequestScreen> {
  static const _steps = 5;

  final _detail = TextEditingController();
  late int _step = widget.category == null ? 1 : 2;
  late RequestDraft _draft = RequestDraft(
    category: widget.category,
    scheduled: widget.schedule,
    address: ref.read(profileProvider).mainAddress,
  );
  bool _publishing = false;

  @override
  void dispose() {
    _detail.dispose();
    super.dispose();
  }

  void _update(RequestDraft draft) => setState(() => _draft = draft);

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    setState(() => _step = step);
  }

  void _back() {
    if (_publishing) return;
    _step == 1 ? context.pop() : _goTo(_step - 1);
  }

  void _next() => _goTo(_step + 1);

  Future<void> _addPhoto() async {
    final photo = await pickPhoto(context, ref);
    if (photo == null || !mounted) return;
    _update(_draft.copyWith(photos: [..._draft.photos, photo]));
  }

  void _removePhoto(RequestPhoto photo) => _update(
    _draft.copyWith(
      photos: _draft.photos.where((p) => !identical(p, photo)).toList(),
    ),
  );

  Future<void> _pickSlot() async {
    final slot = await showVisitSlotSheet(context, initial: _draft.slot);
    if (slot == null || !mounted) return;
    _update(_draft.copyWith(scheduled: true, slot: slot));
  }

  Future<void> _pickAddress() async {
    final address = await showAddressPicker(
      context,
      selectedId: _draft.address!.id,
    );
    if (address == null || !mounted) return;
    _update(_draft.copyWith(address: address));
  }

  Future<void> _publish() async {
    if (_publishing) return;
    setState(() => _publishing = true);
    try {
      await ref.read(requestRepositoryProvider).publish(_draft);
      if (!mounted) return;
      final id = ref.read(ordersProvider.notifier).add(_draft);
      showAppSnack(context, 'Solicitud publicada');
      context.go(AppRoutes.offers(id));
    } on RequestException catch (e) {
      if (mounted) showAppSnack(context, e.message);
    } finally {
      if (mounted) setState(() => _publishing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final subject = _step == 1 ? 'Elige categoría' : _draft.category!.label;

    return PopScope(
      canPop: _step == 1 && !_publishing,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: Column(
          children: [
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  AppHeader(
                    title: _step == _steps
                        ? 'Revisa y publica'
                        : 'Nueva solicitud',
                    subtitle: '$subject · paso $_step de $_steps',
                    onBack: _back,
                    trailing: _step == 1
                        ? const AppTag('SIN PAGO AHORA')
                        : null,
                  ),
                  StepProgress(value: _step / _steps),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                // Cada paso empieza arriba.
                key: ValueKey(_step),
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: switch (_step) {
                    1 => _categoryStep(),
                    2 => _firstStep(),
                    3 => _secondStep(),
                    4 => _photosStep(),
                    _ => [_reviewStep()],
                  },
                ),
              ),
            ),
            AppBottomAction(children: _actions()),
          ],
        ),
      ),
    );
  }

  List<Widget> _categoryStep() => [
    const GuidePill(
      Assistant.rosita,
      'No pagas nada hasta que el trabajo esté hecho.',
    ),
    const StepQuestion('¿Qué necesitas?'),
    CategoryGrid(
      columns: 2,
      spacing: 10,
      selectable: true,
      selected: _draft.category,
      onSelected: (c) => _update(_draft.withCategory(c)),
    ),
  ];

  List<Widget> _firstStep() => [
    GuidePill(
      _draft.category!.assistant,
      'Así los técnicos cotizan sin adivinar.',
    ),
    ..._question(
      _draft.category!.first,
      answer: _draft.firstAnswer,
      onAnswer: (a) => _update(_draft.copyWith(firstAnswer: a)),
    ),
    AppTextArea(
      controller: _detail,
      hint: 'Cuéntanos más (opcional)…',
      radius: 14,
      onChanged: (text) => _update(_draft.copyWith(detail: text.trim())),
    ),
    if (sharesContact(_draft.detail))
      Text(
        contactWarning,
        style: AppText.note.copyWith(color: AppColors.error),
      ),
  ];

  List<Widget> _secondStep() => [
    GuidePill(
      _draft.category!.assistant,
      'Así el técnico sabe qué herramientas llevar.',
    ),
    ..._question(
      _draft.category!.second,
      answer: _draft.secondAnswer,
      onAnswer: (a) => _update(_draft.copyWith(secondAnswer: a)),
    ),
  ];

  List<Widget> _question(
    ServiceQuestion question, {
    required String? answer,
    required ValueChanged<String> onAnswer,
  }) => [
    StepQuestion(question.title, hint: question.hint),
    for (final option in question.options)
      RadioOption(
        label: option,
        selected: option == answer,
        onTap: () => onAnswer(option),
      ),
  ];

  List<Widget> _photosStep() => [
    GuidePill(
      _draft.category!.assistant,
      'Una foto ayuda a cotizar sin visita.',
    ),
    const StepQuestion(
      'Fotos del problema',
      hint: 'Hasta ${RequestDraft.maxPhotos} fotos.',
    ),
    PhotoGrid(photos: _draft.photos, onAdd: _addPhoto, onRemove: _removePhoto),
    const NoticeBox(
      'Toma una foto de cerca y otra de lejos para que se vea el lugar.',
      icon: AppIcons.cam,
    ),
  ];

  Widget _reviewStep() => ReviewStep(
    draft: _draft,
    onEdit: () => _goTo(1),
    onSoonest: () => _update(_draft.copyWith(scheduled: false)),
    onSchedule: _pickSlot,
    onChangeAddress: _pickAddress,
  );

  List<Widget> _actions() {
    if (_step == _steps) {
      return [
        AppButton(
          label: 'Publicar y recibir ofertas',
          loading: _publishing,
          onPressed: _draft.isReady ? _publish : null,
        ),
        Text(
          'Gratis. Verás precios cerrados antes de elegir.',
          textAlign: TextAlign.center,
          style: AppText.note,
        ),
      ];
    }

    final canContinue = switch (_step) {
      1 => _draft.category != null,
      2 => _draft.firstAnswer != null && !sharesContact(_draft.detail),
      3 => _draft.secondAnswer != null,
      _ => _draft.photos.isNotEmpty,
    };
    return [
      AppButton(label: 'Siguiente', onPressed: canContinue ? _next : null),
      if (_step == 4 && _draft.photos.isEmpty)
        AppButton(
          label: 'Seguir sin foto',
          style: AppButtonStyle.ghost,
          small: true,
          onPressed: _next,
        ),
    ];
  }
}
