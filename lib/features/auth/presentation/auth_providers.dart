import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/fake_auth_repository.dart';
import '../domain/auth_repository.dart';
import '../domain/login_draft.dart';

/// Aquí se cambia el login simulado por el real.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => const FakeAuthRepository(),
);

final loginDraftProvider = NotifierProvider<LoginDraftNotifier, LoginDraft?>(
  LoginDraftNotifier.new,
);

/// Si ya se verificó el código. Sin sesión, el router solo deja ver el login.
/// SIMULADO: vive en memoria, así que al cerrar la app hay que entrar otra vez.
final sessionProvider = NotifierProvider<SessionNotifier, bool>(
  SessionNotifier.new,
);

class SessionNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void start() => state = true;
}

class LoginDraftNotifier extends Notifier<LoginDraft?> {
  @override
  LoginDraft? build() => null;

  void save(LoginDraft draft) => state = draft;
}
