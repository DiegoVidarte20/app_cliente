import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_providers.dart';
import '../../home/presentation/notifications_providers.dart';
import '../../orders/presentation/orders_providers.dart';
import '../data/mock_profile.dart';
import '../domain/address.dart';
import '../domain/saved_card.dart';
import '../domain/user_profile.dart';

final profileProvider = NotifierProvider<ProfileNotifier, UserProfile>(
  ProfileNotifier.new,
);

/// SIMULADO: vive en memoria y se pierde al cerrar la app.
class ProfileNotifier extends Notifier<UserProfile> {
  @override
  UserProfile build() {
    // El celular y el DNI son los que se escribieron en el login.
    final login = ref.watch(loginDraftProvider);
    if (login == null) return mockProfile;
    return UserProfile(
      fullName: mockProfile.fullName,
      dni: login.dni,
      phone: login.phone,
      nickname: mockProfile.nickname,
      addresses: mockProfile.addresses,
      mainAddressId: mockProfile.mainAddressId,
      cards: mockProfile.cards,
      defaultPayment: mockProfile.defaultPayment,
    );
  }

  String _newId() => '${DateTime.now().microsecondsSinceEpoch}';

  void save({
    required String phone,
    required String nickname,
    required Uint8List? photo,
  }) => state = state.copyWith(phone: phone, nickname: nickname, photo: photo);

  Address addAddress({required String name, required String street}) {
    final address = Address(id: _newId(), name: name, street: street);
    state = state.copyWith(addresses: [...state.addresses, address]);
    return address;
  }

  void setMainAddress(String id) => state = state.copyWith(mainAddressId: id);

  SavedCard addCard({
    required String brand,
    required String last4,
    required String expiry,
    required bool makeDefault,
  }) {
    final card = SavedCard(
      id: _newId(),
      brand: brand,
      last4: last4,
      expiry: expiry,
    );
    state = state.copyWith(
      cards: [...state.cards, card],
      defaultPayment: makeDefault ? card.id : null,
    );
    return card;
  }

  void setDefaultPayment(String id) =>
      state = state.copyWith(defaultPayment: id);

  void setUseWallet(bool value) => state = state.copyWith(useWallet: value);

  void setRuc(String? ruc) => state = state.copyWith(ruc: () => ruc);
}

/// Borra de la memoria todo lo del usuario.
void clearSession(WidgetRef ref) {
  ref
    ..invalidate(ordersProvider)
    ..invalidate(walletProvider)
    ..invalidate(notificationsProvider)
    ..invalidate(sessionProvider)
    ..invalidate(loginDraftProvider)
    ..invalidate(profileProvider);
}
