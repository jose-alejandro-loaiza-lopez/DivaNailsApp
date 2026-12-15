/// Normalizes a date to a calendar day without time or timezone offset.
DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

bool isSameDate(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Formats a calendar date as `yyyy-MM-dd`.
String formatIsoDate(DateTime value) =>
    '${value.year}-${value.month.toString().padLeft(2, '0')}-'
    '${value.day.toString().padLeft(2, '0')}';

/// Parses a stored calendar date defensively.
DateTime parseIsoDate(dynamic value, {DateTime? fallback}) {
  if (value is String) {
    final parsed = DateTime.tryParse(value);
    if (parsed != null) return dateOnly(parsed);
  }
  return fallback ?? DateTime(1970, 1, 1);
}

/// Parses a SQLite timestamp (`YYYY-MM-DD HH:MM:SS`) used for ordering.
DateTime? parseStoredTimestamp(dynamic value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  if (trimmed.isEmpty) return null;
  return DateTime.tryParse(trimmed.replaceFirst(' ', 'T'));
}
