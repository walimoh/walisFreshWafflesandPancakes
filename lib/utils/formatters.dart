/// Formats a date as yyyy-mm-dd. The same format is stored in the database.
String formatDate(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

/// Formats cents as dollars, e.g. 1049 -> "$10.49".
String formatMoney(int cents) {
  return '\$${(cents / 100).toStringAsFixed(2)}';
}

/// Turns text like "12.50" into cents. Returns null if the text is not a valid amount.
int? parseCents(String text) {
  final value = double.tryParse(text.trim());
  if (value == null || value < 0) {
    return null;
  }
  return (value * 100).round();
}

/// Turns cents back into text for a text field, e.g. 1049 -> "10.49".
String centsToText(int cents) {
  return (cents / 100).toStringAsFixed(2);
}
