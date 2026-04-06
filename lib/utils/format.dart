import 'package:intl/intl.dart';

String formatCurrency(double value) {
  return NumberFormat.simpleCurrency().format(value);
}

/// Formats a currency value using compact notation.
String formatCompactCurrency(double value) {
  return NumberFormat.compactCurrency(symbol: NumberFormat.simpleCurrency().currencySymbol).format(value);
}

/// Formats a short day-of-week label (e.g. Mon, Tue).
String formatDayLabel(DateTime date) {
  return DateFormat.E().format(date);
}

/// Formats a human-friendly date.
String formatShortDate(DateTime date) {
  return DateFormat.yMMMd().format(date);
}
