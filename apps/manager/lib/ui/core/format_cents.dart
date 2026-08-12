import 'package:intl/intl.dart';

/// Formats integer cents as USD, for example 1299 as `$12.99`.
final NumberFormat _usd = NumberFormat.currency(
  locale: 'en_US',
  symbol: r'$',
  decimalDigits: 2,
);

String formatCents(int cents) => _usd.format(cents / 100);
