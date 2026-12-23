import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_bottom_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/labeled_field.dart';
import '../../auth/domain/auth_repository.dart';
import '../../auth/domain/login_draft.dart';
import '../../auth/presentation/auth_providers.dart';
import '../../auth/presentation/phone_input_formatter.dart';
import '../../auth/presentation/widgets/phone_field.dart';
import '../../request/presentation/widgets/pick_photo.dart';
import 'profile_providers.dart';
import 'widgets/profile_avatar.dart';
import 'widgets/profile_sheets.dart';

/// Figma: 21b · Editar perfil
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final _original = ref.read(profileProvider);
  late final _phone = TextEditingController(
    text: PhoneInputFormatter.format(_original.phone),
  );
  late final _nickname = TextEditingController(text: _original.nickname);
  late Uint8List? _photo = _original.photo;
  bool _saving = false;

  String get _digits => PhoneInputFormatter.digitsOf(_phone.text);

  bool get _canSave =>
      LoginDraft.isValidPhone(_digits) &&
      (_digits != _original.phone ||
          _nickname.text.trim() != _original.nickname ||
          !identical(_photo, _original.photo));

  @override
  void dispose() {
    _phone.dispose();
    _nickname.dispose();
    super.dispose();
  }

  Future<void> _changePhoto() async {
    final photo = await pickPhoto(context, ref);
    if (photo != null && mounted) setState(() => _photo = photo.bytes);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (_digits != _original.phone && !await _verifyPhone()) return;
    if (!mounted) return;
    ref
        .read(profileProvider.notifier)
        .save(phone: _digits, nickname: _nickname.text.trim(), photo: _photo);
    showAppSnack(context, 'Cambios guardados');
    context.pop();
  }

  Future<bool> _verifyPhone() async {
    setState(() => _saving = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .requestCode(phone: _digits, dni: _original.dni);
    } on AuthException catch (e) {
      if (mounted) showAppSnack(context, e.message);
      return false;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    return mounted && await showVerifyPhoneSheet(context, _digits);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(title: 'Editar perfil', onBack: context.pop),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    _photoPicker(),
                    LabeledField('Nombre', child: _Locked(_original.fullName)),
                    LabeledField(
                      'DNI',
                      note:
                          'Vienen de tu DNI verificado. Si cambió, escríbenos.',
                      child: _Locked('•••• ${_original.dniEnding}'),
                    ),
                    LabeledField(
                      'Celular',
                      note:
                          'Si lo cambias, te enviaremos un código por WhatsApp '
                          'al guardar',
                      child: PhoneField(
                        fieldKey: const Key('profile_phone'),
                        controller: _phone,
                        semanticLabel: 'Celular',
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    LabeledField(
                      '¿Cómo quieres que te llamen?',
                      child: AppTextField(
                        key: const Key('profile_nickname'),
                        controller: _nickname,
                        semanticLabel: '¿Cómo quieres que te llamen?',
                        hint: _original.fullName.split(' ').first,
                        textCapitalization: TextCapitalization.words,
                        inputFormatters: [LengthLimitingTextInputFormatter(20)],
                        suffix: Padding(
                          padding: const EdgeInsets.only(right: 14),
                          child: Align(
                            widthFactor: 1,
                            heightFactor: 1,
                            child: Text('opcional', style: AppText.caption),
                          ),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AppBottomAction(
              children: [
                AppButton(
                  label: 'Guardar cambios',
                  loading: _saving,
                  onPressed: _canSave ? _save : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoPicker() => Center(
    child: Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _changePhoto,
        child: Column(
          spacing: 6,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                ProfileAvatar(_original.copyWith(photo: _photo), size: 76),
                Positioned(
                  left: 50,
                  top: 50,
                  child: Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.brand,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.card, width: 2),
                    ),
                    child: const AppIcon(
                      AppIcons.cam,
                      size: 14,
                      color: AppColors.onBrand,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              'Cambiar foto',
              style: AppText.body(13, weight: FontWeight.w700),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Dato que no se puede editar.
class _Locked extends StatelessWidget {
  const _Locked(this.value);

  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 46),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 1.5),
      ),
      child: Row(
        spacing: 8,
        children: [
          Expanded(
            child: Text(
              value,
              style: AppText.body(14, color: AppColors.textSecondary),
            ),
          ),
          const AppIcon(
            AppIcons.candado,
            size: 16,
            color: AppColors.textSecondary,
          ),
        ],
      ),
    );
  }
}
