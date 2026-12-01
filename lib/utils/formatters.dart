import 'package:intl/intl.dart';

final _dateKeyFormat = DateFormat('yyyy-MM-dd');
final _displayDateFormat = DateFormat('EEE, MMM d, yyyy');

/// Formats cents as a dollar string, e.g. 1049 -> "$10.49".
String formatMoney(int cents) => '\$${(cents / 100).toStringAsFixed(2)}';

/// Parses a dollar amount like "12.5" into cents. Returns null if invalid or negative.
int? parseCents(String input) {
  final value = double.tryParse(input.trim());
  if (value == null || value < 0) return null;
  return (value * 100).round();
}

/// Turns cents back into text for an input field, e.g. 1049 -> "10.49".
String centsToInput(int cents) => (cents / 100).toStringAsFixed(2);

/// Date format used in the database. Sorts correctly as plain text.
String toDateKey(DateTime date) => _dateKeyFormat.format(date);

DateTime fromDateKey(String key) => _dateKeyFormat.parse(key);

String formatDisplayDate(DateTime date) => _displayDateFormat.format(date);
