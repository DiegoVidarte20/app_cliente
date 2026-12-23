const _months = [
  'ene', 'feb', 'mar', 'abr', 'may', 'jun', //
  'jul', 'ago', 'set', 'oct', 'nov', 'dic',
];

/// 10593 → "S/ 105.93". El dinero se guarda en céntimos para no perder exactitud.
String formatMoney(int cents) =>
    'S/ ${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';

/// 118000 → "S/ 1 180". Redondea a soles, para totales.
String formatSoles(int cents) {
  final digits = '${(cents / 100).round()}';
  final grouped = digits.replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+$)'),
    (m) => '${m[1]} ',
  );
  return 'S/ $grouped';
}

/// "10:05"
String formatTime(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// "11:42", en minutos y segundos.
String formatCountdown(Duration d) =>
    '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

/// "31 oct"
String formatDay(DateTime t) => '${t.day} ${_months[t.month - 1]}';

/// "octubre", o "octubre 2025" si no es de este año.
String formatMonth(DateTime t) {
  const names = [
    'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio', //
    'julio', 'agosto', 'setiembre', 'octubre', 'noviembre', 'diciembre',
  ];
  final name = names[t.month - 1];
  return t.year == DateTime.now().year ? name : '$name ${t.year}';
}

/// "hace 4 min"
String formatAgo(DateTime t) {
  final elapsed = DateTime.now().difference(t);
  if (elapsed.inMinutes < 1) return 'hace un momento';
  if (elapsed.inHours < 1) return 'hace ${elapsed.inMinutes} min';
  if (elapsed.inDays < 1) return 'hace ${elapsed.inHours} h';
  return 'hace ${elapsed.inDays} d';
}
