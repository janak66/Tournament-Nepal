import 'package:intl/intl.dart';

class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _nprFormat = NumberFormat('#,##0', 'en_US');

  static String formatNpr(num amount, {bool showSymbol = true}) {
    final formatted = _nprFormat.format(amount.round());
    return showSymbol ? 'Rs. $formatted' : formatted;
  }

  static String formatCompactNpr(num amount) {
    if (amount >= 100000) {
      return 'Rs. ${(amount / 100000).toStringAsFixed(1)}L';
    }
    return formatNpr(amount);
  }
}
