import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_providers.dart';
import '../../features/auth/presentation/login_code_screen.dart';
import '../../features/auth/presentation/login_phone_screen.dart';
import '../../features/history/presentation/history_screen.dart';
import '../../features/home/presentation/assistant_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/home/presentation/notifications_screen.dart';
import '../../features/orders/domain/order.dart';
import '../../features/orders/presentation/chat_screen.dart';
import '../../features/orders/presentation/dispute_screen.dart';
import '../../features/orders/presentation/offers_screen.dart';
import '../../features/orders/presentation/orders_providers.dart';
import '../../features/orders/presentation/orders_screen.dart';
import '../../features/orders/presentation/payment_screen.dart';
import '../../features/orders/presentation/questions_screen.dart';
import '../../features/orders/presentation/rating_screen.dart';
import '../../features/orders/presentation/service_screen.dart';
import '../../features/orders/presentation/technician_screen.dart';
import '../../features/orders/presentation/update_request_screen.dart';
import '../../features/orders/presentation/widgets/order_scope.dart';
import '../../features/profile/presentation/add_card_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/payment_methods_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/request/domain/service_category.dart';
import '../../features/request/presentation/new_request_screen.dart';
import '../widgets/assistant_avatar.dart';
import 'app_routes.dart';
import 'app_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  /// Ruta de una solicitud: la busca por el ":id" y se la pasa a la pantalla.
  /// Si [when] no se cumple, esa pantalla no aplica y va a Mis solicitudes.
  GoRoute order(
    String path,
    Widget Function(Order order, GoRouterState state) screen, {
    required bool Function(Order order, GoRouterState state) when,
  }) => GoRoute(
    path: path,
    redirect: (context, state) {
      final order = ref
          .read(ordersProvider)
          .where((o) => o.id == state.pathParameters['id'])
          .firstOrNull;
      // Si no existe, OrderScope lo avisa.
      return order == null || when(order, state) ? null : AppRoutes.requests;
    },
    builder: (context, state) => OrderScope(
      id: state.pathParameters['id']!,
      builder: (order) => screen(order, state),
    ),
  );

  final router = GoRouter(
    initialLocation: AppRoutes.login,
    redirect: (context, state) =>
        ref.read(sessionProvider) ||
            state.matchedLocation.startsWith(AppRoutes.login)
        ? null
        : AppRoutes.login,
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPhoneScreen(),
        routes: [
          GoRoute(
            path: 'codigo',
            // Sin celular no hay a quién verificar: vuelve al inicio del login.
            redirect: (context, state) =>
                ref.read(loginDraftProvider) == null ? AppRoutes.login : null,
            builder: (context, state) =>
                LoginCodeScreen(draft: ref.read(loginDraftProvider)!),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'notificaciones',
                    builder: (context, state) => const NotificationsScreen(),
                  ),
                  GoRoute(
                    path: 'asistente/:id',
                    redirect: (context, state) =>
                        _assistant(state) == null ? AppRoutes.home : null,
                    builder: (context, state) =>
                        AssistantScreen(assistant: _assistant(state)!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.requests,
                builder: (context, state) => const OrdersScreen(),
                routes: [
                  order(
                    ':id/ofertas',
                    (o, _) => OffersScreen(order: o),
                    when: (o, _) => o.stage == OrderStage.offers,
                  ),
                  order(
                    ':id/servicio',
                    (o, _) => ServiceScreen(order: o),
                    when: (o, _) =>
                        o.stage == OrderStage.searching || o.chosen != null,
                  ),
                  order(
                    ':id/chat',
                    (o, _) => ChatScreen(order: o),
                    when: (o, _) => o.chosen != null,
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.history,
                builder: (context, state) => const HistoryScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      order(
        '/solicitud/:id/actualizar',
        (o, _) => UpdateRequestScreen(order: o),
        when: (o, _) => o.stage == OrderStage.offers,
      ),
      order(
        '/solicitud/:id/preguntas',
        (o, state) => QuestionsScreen(
          order: o,
          technicianId: state.uri.queryParameters['tecnico'],
        ),
        when: (o, _) =>
            o.stage == OrderStage.offers && o.questions.isNotEmpty,
      ),
      order(
        '/solicitud/:id/tecnico/:tecnico',
        (o, state) => TechnicianScreen(
          order: o,
          offer: o.offerOf(state.pathParameters['tecnico']!)!,
        ),
        when: (o, state) => o.offerOf(state.pathParameters['tecnico']!) != null,
      ),
      order(
        '/solicitud/:id/pago',
        (o, _) => PaymentScreen(order: o),
        when: (o, _) => o.stage == OrderStage.finished,
      ),
      order(
        '/solicitud/:id/calificar',
        (o, state) => RatingScreen(
          order: o,
          cashback: int.tryParse(state.uri.queryParameters['ganado'] ?? ''),
        ),
        when: (o, _) => o.canRate,
      ),
      order(
        '/solicitud/:id/disputa',
        (o, _) => DisputeScreen(order: o),
        when: (o, _) => o.stage == OrderStage.finished,
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (context, state) => const EditProfileScreen(),
      ),
      GoRoute(
        path: AppRoutes.paymentMethods,
        builder: (context, state) => const PaymentMethodsScreen(),
      ),
      GoRoute(
        path: AppRoutes.addCard,
        builder: (context, state) => const AddCardScreen(),
      ),
      GoRoute(
        path: AppRoutes.newRequestPath,
        builder: (context, state) {
          final query = state.uri.queryParameters;
          return NewRequestScreen(
            category: ServiceCategory.values.asNameMap()[query['categoria']],
            schedule: query['programar'] == '1',
          );
        },
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

Assistant? _assistant(GoRouterState state) =>
    Assistant.values.asNameMap()[state.pathParameters['id']];
