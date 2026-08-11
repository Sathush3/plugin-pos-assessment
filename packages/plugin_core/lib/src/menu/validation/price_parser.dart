/// Parses USD-style price text directly into integer cents without any
/// floating-point arithmetic.
///
/// Accepted forms: `"12"`, `"12.5"`, `"12.50"`, `"0.99"` — with surrounding
/// whitespace allowed. At most two fractional digits. Returns `null` for
/// anything else (empty, zero, negative, alphabetic, comma/currency symbols,
/// malformed decimals, or more than two fractional digits).
///
/// Examples:
/// - `"12"` -> `1200`
/// - `"12.5"` -> `1250`
/// - `"12.50"` -> `1250`
/// - `" 0.99 "` -> `99`
int? tryParseCents(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) {
    return null;
  }

  // Split on the decimal separator. A second '.' makes the value malformed.
  final dotIndex = trimmed.indexOf('.');
  final hasDot = dotIndex != -1;
  final secondDot = hasDot ? trimmed.indexOf('.', dotIndex + 1) : -1;
  if (secondDot != -1) {
    return null;
  }

  final whole = hasDot ? trimmed.substring(0, dotIndex) : trimmed;
  final fraction = hasDot ? trimmed.substring(dotIndex + 1) : '';

  if (whole.isEmpty && fraction.isEmpty) {
    return null;
  }
  if (!_isDigits(whole)) {
    return null;
  }
  // A decimal point requires 1-2 digits after it; otherwise the string is
  // malformed (e.g. "12." or "12.5.0").
  if (hasDot &&
      (fraction.isEmpty || fraction.length > 2 || !_isDigits(fraction))) {
    return null;
  }

  final wholeValue = int.tryParse(whole);
  final fractionValue = fraction.isEmpty
      ? 0
      : int.tryParse(fraction.padRight(2, '0'));
  if (wholeValue == null || fractionValue == null) {
    return null;
  }
  final wholeCents = wholeValue * 100;
  final fractionCents = fractionValue;
  final cents = wholeCents + fractionCents;

  // Reject zero and negative values; the digits-only checks already exclude
  // negatives, but zero must not represent a purchasable price.
  if (cents <= 0) {
    return null;
  }
  return cents;
}

bool _isDigits(String value) {
  if (value.isEmpty) {
    return false;
  }
  for (final codeUnit in value.codeUnits) {
    if (codeUnit < 0x30 || codeUnit > 0x39) {
      return false;
    }
  }
  return true;
}
