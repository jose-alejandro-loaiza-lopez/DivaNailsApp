const List<String> shortMonthNames = [
  'Ene',
  'Feb',
  'Mar',
  'Abr',
  'May',
  'Jun',
  'Jul',
  'Ago',
  'Sep',
  'Oct',
  'Nov',
  'Dic',
];

const double clientDeleteWidth = 48;

String monthShort(int month) => shortMonthNames[(month - 1).clamp(0, 11)];

String birthdayLabel(int? day, int? month) {
  if (day == null || month == null) return '';
  return '$day ${monthShort(month)}';
}
