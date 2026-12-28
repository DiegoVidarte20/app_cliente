import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_bottom_action.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_error_text.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_list.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/app_toggles.dart';
import '../../profile/domain/saved_card.dart';
import '../../profile/presentation/profile_providers.dart';
import '../data/mock_orders.dart';
import '../domain/order.dart';
import '../domain/order_exception.dart';
import '../domain/payment.dart';
import 'orders_providers.dart';
import 'widgets/before_after.dart';
import 'widgets/sample_qr.dart';

/// Figma: 18a, 18b y 18c · Pago con Yape, Plin o tarjeta
class PaymentScreen extends ConsumerStatefulWidget {
  const PaymentScreen({super.key, required this.order});

  final Order order;

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  late PaymentMethod _method = ref.read(profileProvider).defaultMethod;
  late String? _cardId =
      ref.read(profileProvider).defaultCard?.id ??
      ref.read(profileProvider).cards.firstOrNull?.id;
  bool _paying = false;
  String? _error;

  // Se calcula una vez: pagar mueve la billetera y no debe cambiar el total.
  late final _payment = widget.order.breakdown(
    walletBalance: ref.read(profileProvider).useWallet
        ? ref.read(walletBalanceProvider)
        : 0,
  );

  bool get _byCard => _method == PaymentMethod.card;

  Future<void> _addCard() async {
    final id = await context.push<String>(AppRoutes.addCard);
    if (id != null && mounted) setState(() => _cardId = id);
  }

  Future<void> _pay() async {
    if (_paying) return;
    setState(() {
      _paying = true;
      _error = null;
    });
    try {
      await ref
          .read(ordersProvider.notifier)
          .pay(widget.order.id, _method, _payment);
    } on Exception catch (e) {
      if (!mounted) return;
      setState(() {
        _paying = false;
        _error = orderErrorText(e);
      });
      return;
    }
    if (!mounted) return;
    context.pushReplacement(
      AppRoutes.rating(widget.order.id, cashback: _payment.cashback),
    );
  }

  void _back() {
    if (!_paying) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final total = formatMoney(_payment.total);
    final cards = ref.watch(profileProvider).cards;
    final card = cards.where((c) => c.id == _cardId).firstOrNull;

    return PopScope(
      canPop: !_paying,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              AppHeader(
                title: '${widget.order.chosen!.technician.firstName} terminó',
                subtitle: 'Revisa y paga',
                onBack: _back,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 12,
                    children: [
                      const BeforeAfter(),
                      _summary(),
                      Text(
                        'Paga con',
                        style: AppText.body(14, weight: FontWeight.w700),
                      ),
                      AppSegmented<PaymentMethod>(
                        height: 42,
                        selected: _method,
                        onSelected: (m) {
                          if (!_paying) setState(() => _method = m);
                        },
                        segments: const [
                          (
                            value: PaymentMethod.yape,
                            label: 'Yape',
                            icon: AppIcons.celular,
                            color: AppColors.yape,
                          ),
                          (
                            value: PaymentMethod.plin,
                            label: 'Plin',
                            icon: AppIcons.qr,
                            color: AppColors.plin,
                          ),
                          (
                            value: PaymentMethod.card,
                            label: 'Tarjeta',
                            icon: AppIcons.tarjeta,
                            color: null,
                          ),
                        ],
                      ),
                      if (_byCard) ...[
                        _Cards(
                          cards: cards,
                          selectedId: _cardId,
                          onSelected: (id) {
                            if (!_paying) setState(() => _cardId = id);
                          },
                          onAdd: () {
                            if (!_paying) _addCard();
                          },
                        ),
                        const _CenteredNote(
                          AppIcons.candado,
                          'Se cobra recién al tocar "Pagar"',
                        ),
                      ] else
                        _QrCard(method: _method),
                    ],
                  ),
                ),
              ),
              AppBottomAction(
                children: [
                  if (_error case final error?) AppErrorText(error),
                  AppButton(
                    label: _byCard
                        ? 'Pagar $total con ${card?.brand ?? 'tarjeta'}'
                        : 'Ya pagué $total',
                    icon: _byCard ? AppIcons.candado : null,
                    loading: _paying,
                    onPressed: _byCard && card == null ? null : _pay,
                  ),
                  AppButton(
                    label: 'Algo no está bien, abrir disputa',
                    style: AppButtonStyle.ghost,
                    small: true,
                    onPressed: _paying
                        ? null
                        : () => context.push(AppRoutes.dispute(widget.order.id)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summary() {
    final name = widget.order.chosen!.technician.firstName;
    final extras = widget.order.approvedExtras;
    final labor = extras.fold(_payment.labor, (sum, e) => sum - e.labor);

    return AppCard(
      spacing: 6,
      children: [
        _line('Mano de obra · $name', formatMoney(labor)),
        for (final extra in extras)
          _line('Ampliación · ${extra.concept}', formatMoney(extra.labor)),
        _line('Tarifa CHAMBA (incl. IGV)', formatMoney(_payment.fee)),
        if (_payment.wallet > 0)
          _line(
            'Billetera',
            '− ${formatMoney(_payment.wallet)}',
            color: AppColors.success,
            check: true,
          ),
        if (_payment.advance > 0)
          _line(
            'Adelanto pagado',
            '− ${formatMoney(_payment.advance)}',
            color: AppColors.success,
            check: true,
          ),
        const Divider(height: 1, color: AppColors.border),
        Row(
          spacing: 10,
          children: [
            Text(
              _payment.advance > 0 ? 'Falta pagar' : 'Total',
              style: AppText.body(14, weight: FontWeight.w700),
            ),
            Expanded(
              child: Text(
                formatMoney(_payment.total),
                textAlign: TextAlign.end,
                style: AppText.title(26),
              ),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.successSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '+ ${formatMoney(_payment.pension)} a tu fondo de pensiones',
              style: AppText.body(
                11,
                weight: FontWeight.w700,
                color: AppColors.success,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _line(
    String label,
    String value, {
    Color color = AppColors.textSecondary,
    bool check = false,
  }) => Row(
    spacing: 4,
    children: [
      if (check) AppIcon(AppIcons.check, size: 12, color: color),
      Expanded(
        child: Text(label, style: AppText.body(12, color: color, height: 1.4)),
      ),
      Text(
        value,
        style: AppText.body(12, weight: FontWeight.w700, color: color),
      ),
    ],
  );
}

class _QrCard extends StatelessWidget {
  const _QrCard({required this.method});

  final PaymentMethod method;

  Future<void> _copy(BuildContext context) async {
    await Clipboard.setData(
      ClipboardData(text: mockPaymentPhone.replaceAll(' ', '')),
    );
    if (context.mounted) showAppSnack(context, 'Número copiado');
  }

  @override
  Widget build(BuildContext context) {
    final plin = method == PaymentMethod.plin;

    return AppCard(
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: const SampleQr(),
          ),
        ),
        Text(
          'Escanea con ${plin ? 'Plin' : 'Yape'}',
          textAlign: TextAlign.center,
          style: AppText.body(14, weight: FontWeight.w700),
        ),
        Center(
          child: Container(
            padding: const EdgeInsets.fromLTRB(12, 6, 6, 6),
            decoration: BoxDecoration(
              color: AppColors.soft,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                Flexible(
                  child: Text(
                    plin
                        ? 'Desde la app de tu banco · $mockPaymentPhone'
                        : 'o al $mockPaymentPhone · CHAMBA S.A.C.',
                    style: AppText.body(12, weight: FontWeight.w600),
                  ),
                ),
                Semantics(
                  button: true,
                  child: Material(
                    color: AppColors.card,
                    shape: const StadiumBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _copy(context),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: 4,
                          children: [
                            const AppIcon(AppIcons.copiar, size: 13),
                            Text(
                              'Copiar',
                              style: AppText.body(
                                11.5,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const _CenteredNote(
          AppIcons.shield,
          'El pago se confirma solo, en segundos',
        ),
      ],
    );
  }
}

class _CenteredNote extends StatelessWidget {
  const _CenteredNote(this.icon, this.text);

  final AppIcons icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 5,
      children: [
        AppIcon(icon, size: 12, color: AppColors.textSecondary),
        Flexible(
          child: Text(text, style: AppText.caption.copyWith(fontSize: 11.5)),
        ),
      ],
    );
  }
}

class _Cards extends StatelessWidget {
  const _Cards({
    required this.cards,
    required this.selectedId,
    required this.onSelected,
    required this.onAdd,
  });

  final List<SavedCard> cards;
  final String? selectedId;
  final ValueChanged<String> onSelected;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return AppListCard(
      children: [
        for (final card in cards)
          AppListRow(
            leading: const AppIconBox(AppIcons.tarjeta),
            title: card.label,
            detail: card.detail,
            selected: card.id == selectedId,
            trailing: AppRadioDot(selected: card.id == selectedId),
            onTap: () => onSelected(card.id),
          ),
        AppListRow(
          leading: const AppIcon(AppIcons.mas, size: 18),
          title: 'Usar otra tarjeta',
          onTap: onAdd,
        ),
      ],
    );
  }
}
