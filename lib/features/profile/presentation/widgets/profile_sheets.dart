import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_list.dart';
import '../../../../core/widgets/app_sheet.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/app_toggles.dart';
import '../../../../core/widgets/labeled_field.dart';
import '../../../auth/domain/auth_repository.dart';
import '../../../auth/domain/login_draft.dart';
import '../../../auth/presentation/auth_providers.dart';
import '../../../auth/presentation/widgets/code_input.dart';
import '../../domain/address.dart';
import '../profile_providers.dart';

// Estas hojas no están en el Figma: siguen el estilo de las demás.

/// Agrega una dirección y la devuelve, o null si se cierra.
Future<Address?> showAddAddressSheet(BuildContext context) =>
    showAppSheet(context, (context) => const _AddAddress());

/// Elige entre las direcciones guardadas o agrega una nueva.
Future<Address?> showAddressPicker(
  BuildContext context, {
  required String selectedId,
}) => showAppSheet(context, (context) => _AddressPicker(selectedId));

/// Pide el RUC para la factura.
Future<String?> showRucSheet(BuildContext context) =>
    showAppSheet(context, (context) => const _RucForm());

/// Pide el código que se envió al celular nuevo. True si se verificó.
Future<bool> showVerifyPhoneSheet(BuildContext context, String phone) async =>
    await showAppSheet<bool>(context, (context) => _VerifyPhone(phone)) ??
    false;

class _SheetColumn extends StatelessWidget {
  const _SheetColumn({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        Text(title, style: AppText.title(19)),
        ...children,
      ],
    );
  }
}

class _AddAddress extends ConsumerStatefulWidget {
  const _AddAddress();

  @override
  ConsumerState<_AddAddress> createState() => _AddAddressState();
}

class _AddAddressState extends ConsumerState<_AddAddress> {
  final _name = TextEditingController();
  final _street = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _street.dispose();
    super.dispose();
  }

  void _save() => Navigator.pop(
    context,
    ref
        .read(profileProvider.notifier)
        .addAddress(name: _name.text.trim(), street: _street.text.trim()),
  );

  @override
  Widget build(BuildContext context) {
    final ready =
        _name.text.trim().isNotEmpty && _street.text.trim().isNotEmpty;

    return _SheetColumn(
      title: 'Agregar dirección',
      children: [
        LabeledField(
          'Lugar',
          child: AppTextField(
            controller: _name,
            semanticLabel: 'Lugar',
            hint: 'Edificio, casa o dpto',
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
          ),
        ),
        LabeledField(
          'Dirección',
          child: AppTextField(
            controller: _street,
            semanticLabel: 'Dirección',
            hint: 'Calle, número y distrito',
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
          ),
        ),
        AppButton(label: 'Guardar dirección', onPressed: ready ? _save : null),
      ],
    );
  }
}

class _AddressPicker extends ConsumerWidget {
  const _AddressPicker(this.selectedId);

  final String selectedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return _SheetColumn(
      title: '¿Dónde es el servicio?',
      children: [
        AppListCard(
          children: [
            for (final address in ref.watch(profileProvider).addresses)
              AppListRow(
                leading: const AppIcon(AppIcons.pin, size: 18),
                title: address.name,
                detail: address.street,
                titleSize: 13,
                selected: address.id == selectedId,
                trailing: AppRadioDot(selected: address.id == selectedId),
                onTap: () => Navigator.pop(context, address),
              ),
            AppListRow(
              leading: const AppIcon(AppIcons.mas, size: 18),
              title: 'Agregar dirección',
              titleSize: 13,
              onTap: () async {
                final added = await showAddAddressSheet(context);
                if (added != null && context.mounted) {
                  Navigator.pop(context, added);
                }
              },
            ),
          ],
        ),
      ],
    );
  }
}

class _RucForm extends StatefulWidget {
  const _RucForm();

  @override
  State<_RucForm> createState() => _RucFormState();
}

class _RucFormState extends State<_RucForm> {
  final _ruc = TextEditingController();

  bool get _isValid => RegExp(r'^(10|15|16|17|20)\d{9}$').hasMatch(_ruc.text);

  @override
  void dispose() {
    _ruc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetColumn(
      title: 'Factura con RUC',
      children: [
        LabeledField(
          'RUC',
          note:
              'Se usa en el comprobante de CHAMBA. La boleta del técnico '
              'siempre va con tu DNI.',
          child: AppTextField(
            controller: _ruc,
            semanticLabel: 'RUC',
            hint: '11 dígitos',
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(11),
            ],
            onChanged: (_) => setState(() {}),
          ),
        ),
        AppButton(
          label: 'Guardar RUC',
          onPressed: _isValid ? () => Navigator.pop(context, _ruc.text) : null,
        ),
      ],
    );
  }
}

class _VerifyPhone extends ConsumerStatefulWidget {
  const _VerifyPhone(this.phone);

  final String phone;

  @override
  ConsumerState<_VerifyPhone> createState() => _VerifyPhoneState();
}

class _VerifyPhoneState extends ConsumerState<_VerifyPhone> {
  final _code = TextEditingController();
  bool _verifying = false;
  String? _error;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_code.text.length != LoginDraft.codeLength || _verifying) return;
    setState(() {
      _verifying = true;
      _error = null;
    });
    try {
      await ref
          .read(authRepositoryProvider)
          .verifyCode(phone: widget.phone, code: _code.text);
      if (mounted) Navigator.pop(context, true);
    } on AuthException catch (e) {
      if (!mounted) return;
      _code.clear();
      setState(() {
        _verifying = false;
        _error = e.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SheetColumn(
      title: 'Verifica tu celular',
      children: [
        Text(
          'Enviamos un código por WhatsApp al +51 ${widget.phone}.',
          style: AppText.note,
        ),
        CodeInput(
          controller: _code,
          length: LoginDraft.codeLength,
          enabled: !_verifying,
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _verify(),
        ),
        if (_error != null)
          Text(_error!, style: AppText.note.copyWith(color: AppColors.error)),
        AppButton(
          label: 'Verificar y guardar',
          loading: _verifying,
          onPressed: _code.text.length == LoginDraft.codeLength
              ? _verify
              : null,
        ),
      ],
    );
  }
}
