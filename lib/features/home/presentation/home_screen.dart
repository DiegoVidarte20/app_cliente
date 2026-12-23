import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_count_badge.dart';
import '../../../core/widgets/app_icon.dart';
import '../../../core/widgets/app_icon_button.dart';
import '../../../core/widgets/app_snack.dart';
import '../../../core/widgets/assistant_avatar.dart';
import '../../orders/presentation/orders_providers.dart';
import '../../profile/presentation/profile_providers.dart';
import '../../request/presentation/widgets/category_grid.dart';
import '../domain/home_models.dart';
import 'home_providers.dart';
import 'notifications_providers.dart';
import 'widgets/active_order_card.dart';

/// Figma: 03 · Inicio
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeSummaryProvider);
    final profile = ref.watch(profileProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              _Greeting(
                name: profile.displayName,
                place: profile.mainAddress.shortName,
                wallet: formatMoney(ref.watch(walletBalanceProvider)),
                unread: ref.watch(unreadCountProvider),
              ),
              if (ref.watch(featuredOrderProvider) case final order?)
                ActiveOrderCard(
                  order: order,
                  others: ref.watch(activeOrdersProvider).length - 1,
                ),
              const _RequestCard(),
              if (home.offers.firstOrNull case final offer?)
                _OfferCard(offer: offer),
              const _SectionTitle(
                'Tus asistentes',
                'te avisan cuando hay ofertas',
              ),
              _Assistants(home: home),
              _SectionTitle('Servicios', home.zone),
              CategoryGrid(
                columns: 3,
                spacing: 8,
                onSelected: (c) =>
                    context.push(AppRoutes.newRequest(category: c.name)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({
    required this.name,
    required this.place,
    required this.wallet,
    required this.unread,
  });

  final String name;
  final String place;
  final String wallet;
  final int unread;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text('Hola, $name', style: AppText.title(24)),
              Row(
                spacing: 6,
                children: [
                  const AppIcon(
                    AppIcons.pin,
                    size: 15,
                    color: AppColors.textSecondary,
                  ),
                  Flexible(child: Text(place, style: AppText.caption)),
                ],
              ),
            ],
          ),
        ),
        _Wallet(amount: wallet),
        _BellButton(unread: unread),
      ],
    );
  }
}

/// Saldo de la billetera. Al tocarlo abre Historial, donde está el detalle.
class _Wallet extends StatelessWidget {
  const _Wallet({required this.amount});

  final String amount;

  @override
  Widget build(BuildContext context) {
    void open() => context.go(AppRoutes.history);

    return Semantics(
      button: true,
      label: 'Billetera $amount, ver historial',
      excludeSemantics: true,
      onTap: open,
      child: SizedBox(
        height: 42,
        child: Center(
          child: Material(
            color: AppColors.soft,
            shape: const StadiumBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: open,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 12, 8),
                child: Row(
                  spacing: 5,
                  children: [
                    const AppIcon(AppIcons.wallet, size: 16),
                    Text(
                      amount,
                      style: AppText.body(13, weight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.unread});

  final int unread;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        AppIconButton(
          icon: AppIcons.bell,
          tooltip: unread == 0
              ? 'Notificaciones'
              : 'Notificaciones, $unread sin leer',
          onPressed: () => context.push(AppRoutes.notifications),
        ),
        if (unread > 0)
          Positioned(
            right: -4,
            top: -4,
            child: IgnorePointer(
              child: ExcludeSemantics(child: AppCountBadge(unread)),
            ),
          ),
      ],
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.brand,
      borderColor: AppColors.brand,
      children: [
        Text(
          '¿Qué necesitas arreglar hoy?',
          style: AppText.title(21, color: AppColors.onBrand, height: 1.2),
        ),
        Text(
          'Sube una foto, recibe ofertas con precio cerrado y paga al terminar.',
          style: AppText.note.copyWith(color: AppColors.onBrandSoft),
        ),
        Row(
          spacing: 8,
          children: [
            Expanded(
              child: AppButton(
                label: 'Pedir ahora',
                icon: AppIcons.cam,
                style: AppButtonStyle.lime,
                onPressed: () => context.push(AppRoutes.newRequest()),
              ),
            ),
            Expanded(
              child: AppButton(
                label: 'Programar',
                style: AppButtonStyle.ghostOnBrand,
                onPressed: () =>
                    context.push(AppRoutes.newRequest(schedule: true)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.offer});

  final AssistantOffer offer;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      borderColor: AppColors.onBrandSoft,
      borderWidth: 1.5,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'TIENES 1 OFERTA',
                style: AppText.overline(color: AppColors.brand),
              ),
            ),
            Text(offer.ago, style: AppText.caption.copyWith(fontSize: 11)),
          ],
        ),
        Row(
          spacing: 10,
          children: [
            AssistantAvatar(offer.assistant, size: 40),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    offer.shortTitle,
                    style: AppText.body(
                      14,
                      weight: FontWeight.w700,
                      height: 1.4,
                    ),
                  ),
                  Text(offer.shortDetail, style: AppText.note),
                ],
              ),
            ),
            Text(formatSoles(offer.price), style: AppText.title(20)),
          ],
        ),
        AppButton(
          label: 'Reservar',
          small: true,
          onPressed: () =>
              context.push(AppRoutes.assistant(offer.assistant.name)),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, this.detail);

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: 10,
      children: [
        Semantics(header: true, child: Text(title, style: AppText.title(15))),
        Expanded(
          child: Text(detail, textAlign: TextAlign.end, style: AppText.caption),
        ),
      ],
    );
  }
}

class _Assistants extends StatelessWidget {
  const _Assistants({required this.home});

  final HomeSummary home;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 14,
        children: [
          for (final assistant in Assistant.values)
            _AssistantItem(
              assistant: assistant,
              hasOffer: home.offerOf(assistant) != null,
            ),
        ],
      ),
    );
  }
}

class _AssistantItem extends StatelessWidget {
  const _AssistantItem({required this.assistant, required this.hasOffer});

  final Assistant assistant;
  final bool hasOffer;

  void _open(BuildContext context) => hasOffer
      ? context.push(AppRoutes.assistant(assistant.name))
      : showAppSnack(context, '${assistant.label} no tiene ofertas por ahora');

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${assistant.label}, ${hasOffer ? '1 oferta' : 'sin ofertas'}',
      excludeSemantics: true,
      onTap: () => _open(context),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _open(context),
        child: SizedBox(
          width: 66,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Column(
                spacing: 4,
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: hasOffer ? AppColors.brand : AppColors.border,
                        width: 2,
                      ),
                    ),
                    child: AssistantAvatar(assistant),
                  ),
                  Text(
                    assistant.label,
                    textAlign: TextAlign.center,
                    style: AppText.body(11, weight: FontWeight.w700),
                  ),
                ],
              ),
              if (hasOffer)
                const Positioned(
                  left: 46,
                  top: -2,
                  child: AppCountBadge(1, ring: true),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
