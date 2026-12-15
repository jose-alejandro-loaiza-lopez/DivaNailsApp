import 'dart:math' as math;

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

/// One billed appointment inside the reporting period. Used by dashboards and
/// the detailed Excel export; the PDF keeps only the summarized figures.
class IncomeReportLine {
  const IncomeReportLine({
    required this.date,
    required this.clientName,
    required this.services,
    required this.staffName,
    required this.billedCents,
    required this.collectedCents,
  });

  final DateTime date;
  final String clientName;
  final String services;
  final String staffName;
  final int billedCents;
  final int collectedCents;

  Money get billedMoney => Money.fromCents(billedCents);
  Money get collectedMoney => Money.fromCents(collectedCents);

  int get pendingCents => math.max(0, billedCents - collectedCents);

  Money get pendingMoney => Money.fromCents(pendingCents);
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
    int? unitPriceCents,
    this.quantity = 1,
    this.description = '',
  }) : unitPriceCents = unitPriceCents ?? amountCents;

  final String name;
  final DateTime spentOn;

  /// Total expense amount (unit price × quantity).
  final int amountCents;
  final int unitPriceCents;
  final int quantity;
  final String description;

  Money get amountMoney => Money.fromCents(amountCents);
  Money get unitPriceMoney => Money.fromCents(unitPriceCents);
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
    this.incomeLines = const [],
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
  final List<IncomeReportLine> incomeLines;

  Money get grossMoney => Money.fromCents(grossCents);
  Money get paymentsReceivedMoney => Money.fromCents(paymentsReceivedCents);
  Money get manicuristPayMoney => Money.fromCents(manicuristPayCents);
  Money get fixedExpensesMoney => Money.fromCents(fixedExpensesCents);
  Money get variableExpensesMoney => Money.fromCents(variableExpensesCents);
  Money get totalExpensesMoney =>
      Money.fromCents(fixedExpensesCents + variableExpensesCents);
  Money get totalCostsAndExpensesMoney => Money.fromCents(
    manicuristPayCents + fixedExpensesCents + variableExpensesCents,
  );

  int get netIncomeCents =>
      grossCents -
      manicuristPayCents -
      fixedExpensesCents -
      variableExpensesCents;

  Money get netIncomeMoney => Money.fromCents(netIncomeCents);

  /// Amount billed but not collected. Overpayments are shown as zero; they are
  /// not netted against other appointments to avoid hiding collection issues.
  int get pendingCollectionCents =>
      math.max(0, grossCents - paymentsReceivedCents);

  Money get pendingCollectionMoney => Money.fromCents(pendingCollectionCents);

  /// Collected / billed, clamped to 0..1 for presentation.
  double get collectionRate {
    if (grossCents <= 0) return 0;
    return (paymentsReceivedCents / grossCents).clamp(0.0, 1.0);
  }

  /// Inclusive count of calendar months touched by the period.
  int get periodMonthCount {
    final months = (to.year - from.year) * 12 + (to.month - from.month) + 1;
    return months < 1 ? 1 : months;
  }

  Money get averageMonthlyGrossMoney =>
      Money.fromCents((grossCents / periodMonthCount).round());

  double get totalExpenses => totalExpensesMoney.amount;

  double get netIncome => netIncomeMoney.amount;

  /// Null when there is no gross income to compare against.
  double? get netMargin {
    if (grossCents <= 0) return null;
    return netIncomeMoney.cents / grossCents * 100;
  }

  bool get hasAppointmentsWithoutManicurist =>
      appointmentsWithoutManicurist > 0;

  bool get isEmpty => grossCents == 0 && totalCostsAndExpensesMoney.cents == 0;
}
