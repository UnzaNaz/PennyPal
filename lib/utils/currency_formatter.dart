import 'package:intl/intl.dart';

/// Central currency formatter — PennyPal displays amounts in PKR.
/// If you ever need to change currency again, this is the only file
/// that needs updating; every screen calls this instead of hardcoding
/// a symbol.
final _numberFormat = NumberFormat('#,##0.00', 'en_US');

String formatCurrency(double amount) {
  return 'PKR ${_numberFormat.format(amount)}';
}

/// Signed version for transaction rows — e.g. "+PKR 500.00" / "-PKR 120.00"
String formatSignedCurrency(double amount, {required bool isPositive}) {
  final sign = isPositive ? '+' : '-';
  return '$sign${formatCurrency(amount)}';
}
