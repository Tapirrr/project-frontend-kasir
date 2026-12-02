import 'package:intl/intl.dart';

class AppFormatters {
  static final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');
  static final DateFormat _dateOnlyFormat = DateFormat('dd MMMM yyyy', 'id_ID');
  static final DateFormat _timeOnlyFormat = DateFormat('HH:mm', 'id_ID');

  static String rupiah(dynamic amount) {
    if (amount == null) return 'Rp 0';
    double value = 0.0;
    if (amount is num) {
      value = amount.toDouble();
    } else {
      value = double.tryParse(amount.toString()) ?? 0.0;
    }
    return _currencyFormat.format(value);
  }

  static String dateTime(dynamic dateStr) {
    if (dateStr == null || dateStr.toString().isEmpty) return '-';
    try {
      final date = DateTime.parse(dateStr.toString()).toLocal();
      return _dateFormat.format(date);
    } catch (_) {
      return dateStr.toString();
    }
  }

  static String dateOnly(dynamic dateStr) {
    if (dateStr == null || dateStr.toString().isEmpty) return '-';
    try {
      final date = DateTime.parse(dateStr.toString()).toLocal();
      return _dateOnlyFormat.format(date);
    } catch (_) {
      return dateStr.toString();
    }
  }

  static String timeOnly(dynamic dateStr) {
    if (dateStr == null || dateStr.toString().isEmpty) return '-';
    try {
      final date = DateTime.parse(dateStr.toString()).toLocal();
      return _timeOnlyFormat.format(date);
    } catch (_) {
      return dateStr.toString();
    }
  }
}
