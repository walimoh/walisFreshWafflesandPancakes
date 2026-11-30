/// Formats cents as a dollar string, e.g. 1049 -> "$10.49".
String formatMoney(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';
