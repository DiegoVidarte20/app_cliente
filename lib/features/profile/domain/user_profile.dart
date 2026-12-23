import 'dart:typed_data';

import '../../orders/domain/payment.dart';
import 'address.dart';
import 'saved_card.dart';

class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.dni,
    required this.phone,
    required this.addresses,
    required this.mainAddressId,
    required this.cards,
    required this.defaultPayment,
    this.nickname = '',
    this.photo,
    this.useWallet = true,
    this.ruc,
  });

  final String fullName;
  final String dni;

  /// 9 dígitos, sin +51.
  final String phone;
  final String nickname;
  final Uint8List? photo;
  final List<Address> addresses;
  final String mainAddressId;
  final List<SavedCard> cards;

  /// 'yape', 'plin' o el id de una tarjeta.
  final String defaultPayment;
  final bool useWallet;

  /// Con RUC se pide factura; sin él, boleta.
  final String? ruc;

  String get displayName =>
      nickname.isEmpty ? fullName.split(' ').first : nickname;

  String get initials => fullName
      .split(' ')
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0].toUpperCase())
      .join();

  String get dniEnding => dni.substring(dni.length - 4);

  String get maskedPhone =>
      '${phone.substring(0, 3)} ··· ${phone.substring(6)}';

  Address get mainAddress => addresses.firstWhere((a) => a.id == mainAddressId);

  SavedCard? get defaultCard =>
      cards.where((c) => c.id == defaultPayment).firstOrNull;

  PaymentMethod get defaultMethod => switch (defaultPayment) {
    'yape' => PaymentMethod.yape,
    'plin' => PaymentMethod.plin,
    _ => PaymentMethod.card,
  };

  String get defaultPaymentLabel => defaultCard?.label ?? defaultMethod.label;

  UserProfile copyWith({
    String? phone,
    String? nickname,
    Uint8List? photo,
    List<Address>? addresses,
    String? mainAddressId,
    List<SavedCard>? cards,
    String? defaultPayment,
    bool? useWallet,
    String? Function()? ruc,
  }) => UserProfile(
    fullName: fullName,
    dni: dni,
    phone: phone ?? this.phone,
    nickname: nickname ?? this.nickname,
    photo: photo ?? this.photo,
    addresses: addresses ?? this.addresses,
    mainAddressId: mainAddressId ?? this.mainAddressId,
    cards: cards ?? this.cards,
    defaultPayment: defaultPayment ?? this.defaultPayment,
    useWallet: useWallet ?? this.useWallet,
    ruc: ruc == null ? this.ruc : ruc(),
  );
}
