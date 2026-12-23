import 'dart:math' as math;

/// Un abono de la billetera, en céntimos.
class WalletCredit {
  const WalletCredit(this.amount, this.expiresAt);

  final int amount;
  final DateTime expiresAt;
}

/// Cada abono vence por separado, [validity] después de ganarlo.
class Wallet {
  const Wallet(this._credits);

  static const validity = Duration(days: 60);

  final List<WalletCredit> _credits;

  /// Vigentes, del que vence antes al que vence después.
  List<WalletCredit> creditsAt(DateTime now) =>
      _credits.where((c) => c.expiresAt.isAfter(now)).toList()
        ..sort((a, b) => a.expiresAt.compareTo(b.expiresAt));

  int balanceAt(DateTime now) =>
      creditsAt(now).fold(0, (sum, c) => sum + c.amount);

  Wallet earn(int amount, DateTime now) => amount <= 0
      ? this
      : Wallet([..._credits, WalletCredit(amount, now.add(validity))]);

  /// Gasta primero lo que vence antes.
  Wallet spend(int amount, DateTime now) {
    var pending = amount;
    final left = <WalletCredit>[];
    for (final credit in creditsAt(now)) {
      final used = math.min(pending, credit.amount);
      pending -= used;
      if (credit.amount > used) {
        left.add(WalletCredit(credit.amount - used, credit.expiresAt));
      }
    }
    return Wallet(left);
  }
}
