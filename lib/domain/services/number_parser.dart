/// Parses a user-entered decimal, accepting both `,` and `.` separators.
///
/// Returns `null` for empty or malformed input.
double? parseDecimal(String input) {
  final normalized = input.trim().replaceAll(',', '.');
  if (normalized.isEmpty) return null;
  return double.tryParse(normalized);
}
