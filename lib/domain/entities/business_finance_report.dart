import '../services/money.dart';

class ManicuristIncomeLine {
  const ManicuristIncomeLine({
    required this.name,
    required this.appointments,
    required this.grossCents,
    required this.percentage,
    required this.payCents,
  });

  final String name;
  final int appointments;
  final int grossCents;
  final double percentage;
  final int payCents;

  Money get grossMoney => Money.fromCents(grossCents);
  Money get payMoney => Money.fromCents(payCents);
}

class FixedExpenseReportLine {
  const FixedExpenseReportLine({
    required this.name,
    required this.dueDate,
    required this.paidOn,
    required this.amountCents,
    this.notes = '',
  });

  final String name;
  final DateTime dueDate;
  final DateTime paidOn;
  final int amountCents;
  final String notes;

  Money get amountMoney => Money.fromCents(amountCents);
}

class VariableExpenseReportLine {
  const VariableExpenseReportLine({
    required this.name,
    required this.spentOn,
    required this.amountCents,
    this.description = '',
  });

  final String name;
  final DateTime spentOn;
  final int amountCents;
  final String description;

  Money get amountMoney => Money.fromCents(amountCents);
}

/// Business-level income for a period.
class BusinessFinanceReport {
  const BusinessFinanceReport({
    required this.from,
    required this.to,
    required this.grossCents,
    required this.paymentsReceivedCents,
    required this.manicuristPayCents,
    required this.fixedExpensesCents,
    required this.variableExpensesCents,
    required this.appointmentCount,
    required this.appointmentsWithoutManicurist,
    required this.manicurists,
    required this.fixedExpenses,
    required this.variableExpenses,
  });

  final DateTime from;
  final DateTime to;
  final int grossCents;
  final int paymentsReceivedCents;
  final int manicuristPayCents;
  final int fixedExpensesCents;
  final int variableExpensesCents;
  final int appointmentCount;
  final int appointmentsWithoutManicurist;
  final List<ManicuristIncomeLine> manicurists;
  final List<FixedExpenseReportLine> fixedExpenses;
  final List<VariableExpenseReportLine> variableExpenses;

  Money get grossMoney => Money.fromCents(grossCents);
  Money get paymentsReceivedMoney => Money.fromCents(paymentsReceivedCents);
  Money get manicuristPayMoney => Money.fromCents(manicuristPayCents);
  Money get fixedExpensesMoney => Money.fromCents(fixedExpensesCents);
  Money get variableExpensesMoney => Money.fromCents(variableExpensesCents);
  Money get totalExpensesMoney =>
      Money.fromCents(fixedExpensesCents + variableExpensesCents);

  int get netIncomeCents =>
      grossCents -
      manicuristPayCents -
      fixedExpensesCents -
      variableExpensesCents;

  Money get netIncomeMoney => Money.fromCents(netIncomeCents);

  double get totalExpenses => totalExpensesMoney.amount;

  double get netIncome => netIncomeMoney.amount;

  /// Null when there is no gross income to compare against.
  double? get netMargin {
    if (grossCents <= 0) return null;
    return netIncomeMoney.cents / grossCents * 100;
  }

  bool get hasAppointmentsWithoutManicurist =>
      appointmentsWithoutManicurist > 0;
}
