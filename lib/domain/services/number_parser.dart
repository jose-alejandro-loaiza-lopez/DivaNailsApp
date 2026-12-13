/// Parses a user-entered decimal, accepting both `,` and `.` separators.
///
/// Copied/pasted values such as `1.234,56` and `1.500` are interpreted as
/// Colombian-formatted amounts (dot thousands, comma decimals), while plain
/// `12.5` and `12,5` remain decimal values.
///
/// Returns `null` for empty or malformed input.
double? parseDecimal(String input) {
  var normalized = input
      .trim()
      .replaceAll(RegExp(r'[\s\$]'), '')
      .replaceAll('\u00A0', '');
  if (normalized.isEmpty) return null;

  final negative = normalized.startsWith('-');
  if (negative) normalized = normalized.substring(1);
  if (normalized.isEmpty) return null;

  if (normalized.contains(',')) {
    // Spanish/Colombian format: dots are thousands, comma is decimal.
    normalized = normalized.replaceAll('.', '').replaceAll(',', '.');
  } else if (normalized.contains('.')) {
    final parts = normalized.split('.');
    final validGroups =
        parts.first.isNotEmpty &&
        parts.skip(1).every((part) => part.length == 3);
    final looksLikeThousands =
        (parts.length > 2 && validGroups) ||
        (parts.length == 2 &&
            validGroups &&
            parts[0].isNotEmpty &&
            parts[0] != '0');
    if (looksLikeThousands) {
      // 1.500 -> 1500; 100.000 -> 100000.
      normalized = parts.join();
    }
  }

  final parsed = double.tryParse(negative ? '-$normalized' : normalized);
  return parsed;
}
