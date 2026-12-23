import 'package:intl/intl.dart';

/// Formatting helpers for currency, dates, and display labels.
class Formatters {
  Formatters._();

  static final NumberFormat _currency = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
  );

  static final DateFormat _shortDate = DateFormat('MMM d, yyyy');

  static String currency(double value) => _currency.format(value);

  static String date(DateTime? dateTime) {
    if (dateTime == null) return 'Recent';
    return _shortDate.format(dateTime.toLocal());
  }

  static String percentage(double value) {
    final rounded = value.round();
    return '-$rounded%';
  }

  static String titleCase(String value) {
    if (value.isEmpty) return value;
    return value
        .replaceAll('-', ' ')
        .replaceAll('_', ' ')
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((w) => '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}')
        .join(' ');
  }
}
