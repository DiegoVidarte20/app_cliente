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

class LoginDraftNotifier extends Notifier<LoginDraft?> {
  @override
  LoginDraft? build() => null;

  void save(LoginDraft draft) => state = draft;
}
