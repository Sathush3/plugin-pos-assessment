/// Formats integer cents as a USD currency string without floating-point
/// arithmetic, e.g. 1299 -> `$12.99`.
String formatCents(int cents) {
  final whole = cents ~/ 100;
  final fraction = cents % 100;
  final fractionText = fraction.toString().padLeft(2, '0');
  return '\$$whole.$fractionText';
}
