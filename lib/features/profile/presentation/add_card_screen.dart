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
import '../../../core/widgets/app_toggles.dart';
import '../../../core/widgets/labeled_field.dart';
import '../domain/saved_card.dart';
import 'card_formatters.dart';
import 'profile_providers.dart';

/// Figma: 21d · Agregar tarjeta. Al guardar devuelve el id de la tarjeta.
///
/// SIMULADO: antes de publicar, estos campos deben ser los del SDK de la
/// pasarela de pago, para que el número y el CVV nunca pasen por CHAMBA.
class AddCardScreen extends ConsumerStatefulWidget {
  const AddCardScreen({super.key});

  @override
  ConsumerState<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends ConsumerState<AddCardScreen> {
  final _number = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();
  late final _name = TextEditingController(
    text: ref.read(profileProvider).fullName,
  );
  bool _makeDefault = true;

  String get _digits => _number.text.replaceAll(' ', '');

  /// Avisa solo cuando ya se escribió todo el número y está mal.
  String? get _problem {
    if (_digits.length >= 16 && !CardRules.isValidNumber(_digits)) {
      return 'Revisa el número de la tarjeta';
    }
    if (_expiry.text.length == 5 && !CardRules.isValidExpiry(_expiry.text)) {
      return 'Revisa la fecha: está vencida o no existe';
    }
    return null;
  }

  bool get _isValid =>
      CardRules.isValidNumber(_digits) &&
      CardRules.isValidExpiry(_expiry.text) &&
      CardRules.isValidCvv(_cvv.text, _digits) &&
      _name.text.trim().isNotEmpty;

  @override
  void dispose() {
    _number.dispose();
    _expiry.dispose();
    _cvv.dispose();
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final card = ref
        .read(profileProvider.notifier)
        .addCard(
          brand: CardRules.brandOf(_digits)!,
          last4: _digits.substring(_digits.length - 4),
          expiry: _expiry.text,
          makeDefault: _makeDefault,
        );
    // Sin aviso: la tarjeta ya se ve en la lista, y taparía el botón de pagar.
    context.pop(card.id);
  }

  void _refresh(String _) => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppHeader(title: 'Agregar tarjeta', onBack: context.pop),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    _Preview(
                      number: _digits,
                      name: _name.text,
                      expiry: _expiry.text,
                    ),
                    LabeledField(
                      'Número de tarjeta',
                      child: AppTextField(
                        key: const Key('card_number'),
                        controller: _number,
                        semanticLabel: 'Número de tarjeta',
                        hint: '0000 0000 0000 0000',
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.creditCardNumber],
                        inputFormatters: const [CardNumberFormatter()],
                        onChanged: _refresh,
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 10,
                      children: [
                        Expanded(
                          child: LabeledField(
                            'Vence',
                            child: AppTextField(
                              key: const Key('card_expiry'),
                              controller: _expiry,
                              semanticLabel: 'Vence, mes y año',
                              hint: 'MM/AA',
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [
                                AutofillHints.creditCardExpirationDate,
                              ],
                              inputFormatters: const [CardExpiryFormatter()],
                              onChanged: _refresh,
                            ),
                          ),
                        ),
                        Expanded(
                          child: LabeledField(
                            'CVV',
                            child: AppTextField(
                              key: const Key('card_cvv'),
                              controller: _cvv,
                              semanticLabel: 'CVV',
                              hint: '•••',
                              obscureText: true,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [
                                AutofillHints.creditCardSecurityCode,
                              ],
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(4),
                              ],
                              suffix: IconButton(
                                tooltip: '¿Qué es el CVV?',
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints.tightFor(
                                  width: 44,
                                  height: 40,
                                ),
                                style: IconButton.styleFrom(
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                onPressed: () => showAppSnack(
                                  context,
                                  'Son los 3 dígitos del reverso. En Amex, los '
                                  '4 del frente.',
                                ),
                                icon: const AppIcon(
                                  AppIcons.pregunta,
                                  size: 16,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              onChanged: _refresh,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_problem case final problem?)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          problem,
                          style: AppText.note.copyWith(color: AppColors.error),
                        ),
                      ),
                    LabeledField(
                      'Nombre en la tarjeta',
                      child: AppTextField(
                        controller: _name,
                        semanticLabel: 'Nombre en la tarjeta',
                        textCapitalization: TextCapitalization.words,
                        autofillHints: const [AutofillHints.creditCardName],
                        onChanged: _refresh,
                      ),
                    ),
                    AppCheckbox(
                      'Usar como predeterminado',
                      value: _makeDefault,
                      onChanged: (v) => setState(() => _makeDefault = v),
                    ),
                  ],
                ),
              ),
            ),
            AppBottomAction(
              children: [
                AppButton(
                  label: 'Guardar tarjeta',
                  onPressed: _isValid ? _save : null,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 5,
                  children: [
                    const AppIcon(
                      AppIcons.candado,
                      size: 13,
                      color: AppColors.textSecondary,
                    ),
                    Flexible(
                      child: Text(
                        'No te cobramos nada ahora',
                        style: AppText.caption,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Dibujo de la tarjeta. Solo muestra los 4 primeros y los 4 últimos dígitos.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.number,
    required this.name,
    required this.expiry,
  });

  final String number;
  final String name;
  final String expiry;

  String get _masked {
    final first = number.length >= 4 ? number.substring(0, 4) : '····';
    final last = CardRules.isValidNumber(number)
        ? number.substring(number.length - 4)
        : '····';
    return '$first  ····  ····  $last';
  }

  @override
  Widget build(BuildContext context) {
    final soft = AppText.caption.copyWith(color: AppColors.onBrandSoft);

    return ExcludeSemantics(
      child: Container(
        height: 180,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.brand,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const AppIcon(AppIcons.tarjeta, color: AppColors.onBrand),
                Expanded(
                  child: Text(
                    CardRules.brandOf(number) ?? 'Débito o crédito',
                    textAlign: TextAlign.end,
                    style: soft,
                  ),
                ),
              ],
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _masked,
                style: AppText.title(
                  20,
                  color: AppColors.onBrand,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: Text(
                    name.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: soft.copyWith(letterSpacing: 0.5),
                  ),
                ),
                Text(expiry.isEmpty ? 'MM/AA' : expiry, style: soft),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
