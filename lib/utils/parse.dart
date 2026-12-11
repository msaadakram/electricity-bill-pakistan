/// Numeric parsing helpers that reject NaN and infinite values.
///
/// `double.tryParse` accepts the strings `'NaN'`, `'Infinity'` and
/// `'1e999'`, which pass ordinary `< 0` / `<= 0` range checks and then poison
/// every downstream calculation with NaN or Infinity. Every numeric input in
/// the app is parsed through these helpers so invalid entry is rejected
/// uniformly.
double? parseFiniteDouble(String raw) {
  final value = double.tryParse(raw.trim());
  if (value == null || !value.isFinite) {
    return null;
  }
  return value;
}

/// Parses a whole number (rejects fractions such as `2.5` and out-of-range
/// values such as `1e999`).
int? parseFiniteInt(String raw) {
  final value = parseFiniteDouble(raw);
  if (value == null) {
    return null;
  }
  final rounded = value.roundToDouble();
  if (rounded != value ||
      value > 9007199254740991 ||
      value < -9007199254740991) {
    return null;
  }
  return value.toInt();
}

/// Formats a finite measurement without losing decimals that the user entered
/// and without leaving a pointless trailing `.0`.
///
/// Used both for prefilling editor fields (so reopening a value such as 7.5 W
/// does not silently round it to 8 W) and for the usage summaries.
String formatNumber(double value) {
  if (!value.isFinite) {
    return value.toString();
  }
  final text = value.toString();
  return text.endsWith('.0') ? text.substring(0, text.length - 2) : text;
}
