import '../services/date_only.dart';
import '../services/money.dart';

enum ExpenseFrequency {
  weekly('weekly'),
  biweekly('biweekly'),
  monthly('monthly');

  const ExpenseFrequency(this.dbValue);

  final String dbValue;

  static ExpenseFrequency fromDb(String? value) {
    return ExpenseFrequency.values.firstWhere(
      (frequency) => frequency.dbValue == value,
      orElse: () => ExpenseFrequency.monthly,
    );
  }
}

/// Definition of a recurring fixed expense.
///
/// The amount is an estimate used to calculate upcoming occurrences. Real
/// payments are stored separately in [FixedExpensePayment].
class FixedExpense {
  const FixedExpense({
    this.id,
    required this.name,
    this.description = '',
    required this.amountCents,
    required this.frequency,
    this.weeklyDay,
    this.firstPayDay,
    this.secondPayDay,
    this.monthlyDay,
    required this.startDate,
    this.endDate,
    this.active = true,
  });

  final int? id;
  final String name;
  final String description;
  final int amountCents;
  final ExpenseFrequency frequency;

  /// ISO weekday: 1 = Monday, 7 = Sunday.
  final int? weeklyDay;

  /// Day of month for the first biweekly occurrence (1..31).
  final int? firstPayDay;

  /// Day of month for the second biweekly occurrence (1..31).
  final int? secondPayDay;

  /// Day of month for monthly expenses (1..31).
  final int? monthlyDay;

  final DateTime startDate;
  final DateTime? endDate;
  final bool active;

  Money get amountMoney => Money.fromCents(amountCents);

  double get amount => amountMoney.amount;

  FixedExpense copyWith({
    int? id,
    String? name,
    String? description,
    int? amountCents,
    ExpenseFrequency? frequency,
    int? weeklyDay,
    bool clearWeeklyDay = false,
    int? firstPayDay,
    bool clearFirstPayDay = false,
    int? secondPayDay,
    bool clearSecondPayDay = false,
    int? monthlyDay,
    bool clearMonthlyDay = false,
    DateTime? startDate,
    DateTime? endDate,
    bool clearEndDate = false,
    bool? active,
  }) {
    return FixedExpense(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      amountCents: amountCents ?? this.amountCents,
      frequency: frequency ?? this.frequency,
      weeklyDay: clearWeeklyDay ? null : (weeklyDay ?? this.weeklyDay),
      firstPayDay: clearFirstPayDay ? null : (firstPayDay ?? this.firstPayDay),
      secondPayDay: clearSecondPayDay
          ? null
          : (secondPayDay ?? this.secondPayDay),
      monthlyDay: clearMonthlyDay ? null : (monthlyDay ?? this.monthlyDay),
      startDate: startDate ?? this.startDate,
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      active: active ?? this.active,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'amount_cents': amountCents,
      'frequency': frequency.dbValue,
      'weekly_day': weeklyDay,
      'first_pay_day': firstPayDay,
      'second_pay_day': secondPayDay,
      'monthly_day': monthlyDay,
      'start_date': formatIsoDate(startDate),
      'end_date': endDate == null ? null : formatIsoDate(endDate!),
      'active': active ? 1 : 0,
    };
  }

  factory FixedExpense.fromMap(Map<String, dynamic> map) {
    return FixedExpense(
      id: map['id'] as int?,
      name: (map['name'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      amountCents: (map['amount_cents'] as num?)?.toInt() ?? 0,
      frequency: ExpenseFrequency.fromDb(map['frequency'] as String?),
      weeklyDay: (map['weekly_day'] as num?)?.toInt(),
      firstPayDay: (map['first_pay_day'] as num?)?.toInt(),
      secondPayDay: (map['second_pay_day'] as num?)?.toInt(),
      monthlyDay: (map['monthly_day'] as num?)?.toInt(),
      startDate: parseIsoDate(map['start_date']),
      endDate: map['end_date'] == null ? null : parseIsoDate(map['end_date']),
      active: ((map['active'] as num?)?.toInt() ?? 1) == 1,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is FixedExpense &&
      other.id == id &&
      other.name == name &&
      other.description == description &&
      other.amountCents == amountCents &&
      other.frequency == frequency &&
      other.weeklyDay == weeklyDay &&
      other.firstPayDay == firstPayDay &&
      other.secondPayDay == secondPayDay &&
      other.monthlyDay == monthlyDay &&
      isSameDate(other.startDate, startDate) &&
      _sameNullableDate(other.endDate, endDate) &&
      other.active == active;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    description,
    amountCents,
    frequency,
    weeklyDay,
    firstPayDay,
    secondPayDay,
    monthlyDay,
    startDate.year,
    startDate.month,
    startDate.day,
    endDate?.year,
    endDate?.month,
    endDate?.day,
    active,
  );
}

bool _sameNullableDate(DateTime? a, DateTime? b) {
  if (a == null || b == null) return a == b;
  return isSameDate(a, b);
}
