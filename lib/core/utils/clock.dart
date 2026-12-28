import 'package:flutter_riverpod/flutter_riverpod.dart';

/// La hora actual. Los tests la fijan, para que los totales del mes y del año no
/// dependan del día en que se corren.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
