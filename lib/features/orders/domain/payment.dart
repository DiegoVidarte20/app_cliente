import 'dart:math' as math;

import 'technician.dart';

enum PaymentMethod {
  yape('Yape'),
  plin('Plin'),
  card('Tarjeta');

  const PaymentMethod(this.label);

  final String label;
}

/// Desglose de lo que se paga, en céntimos, con las reglas del simulador de
/// CHAMBA. Los montos finales debe calcularlos la API.
class PaymentBreakdown {
  PaymentBreakdown({
    required this.price,
    required TechnicianLevel level,
    int walletBalance = 0,
    int? fixedLabor,
    this.advance = 0,
  }) : labor = fixedLabor ?? (price / _factor(level)).round(),
       _walletBalance = walletBalance;

  static const _igv = 0.18;
  static const _cashbackRate = 0.03;
  static const _maxCashback = 3000;
  static const _pensionRate = 0.01;
  static const _maxReceiptForPension = 70000;
  static const _advanceFrom = 30000;
  static const _advanceRate = 0.3;

  static double _factor(TechnicianLevel level) =>
      1 + level.feeRate * (1 + _igv);

  /// Lo que paga el cliente para que el técnico reciba [labor].
  static int priceFor(int labor, TechnicianLevel level) =>
      (labor * _factor(level)).round();

  /// Adelanto que se paga al elegir técnico, si pasa de S/ 300.
  static int advanceFor(int price) =>
      price > _advanceFrom ? (price * _advanceRate).round() : 0;

  final int price;

  /// Lo que ya se pagó al elegir técnico.
  final int advance;

  /// Lo que recibe el técnico. En las ofertas a precio fijo ya viene pactado.
  final int labor;
  final int _walletBalance;

  /// Tarifa CHAMBA, con IGV.
  int get fee => price - labor;

  /// La billetera solo descuenta la tarifa, nunca la mano de obra.
  int get wallet => math.min(_walletBalance, fee);

  /// Lo que falta pagar al terminar.
  int get total => price - wallet - advance;

  /// Todo lo que paga el cliente, con el adelanto.
  int get paid => price - wallet;
  int get cashback => math.min((labor * _cashbackRate).round(), _maxCashback);

  /// 1 % de cada boleta. Las de más de S/ 700 no suman: dividirlas en varias
  /// está pendiente de validar con el contador.
  int get pension => _pensionOf(labor) + _pensionOf(fee);

  static int _pensionOf(int receipt) =>
      receipt <= _maxReceiptForPension ? (receipt * _pensionRate).round() : 0;
}
