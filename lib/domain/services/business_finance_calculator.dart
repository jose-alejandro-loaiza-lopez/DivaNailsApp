import '../entities/appointment.dart';
import '../entities/business_finance_report.dart';
import '../entities/fixed_expense_payment.dart';
import '../entities/manicurist.dart';
import '../entities/variable_expense.dart';
import 'date_only.dart';
import 'stats_calculator.dart';

/// Pure business income calculation.
class BusinessFinanceCalculator {
  const BusinessFinanceCalculator();

  BusinessFinanceReport calculate({
    required DateTime from,
    required DateTime to,
    required List<Appointment> appointments,
    required List<Manicurist> manicurists,
    required List<FixedExpensePayment> fixedPayments,
    required List<VariableExpense> variableExpenses,
  }) {
    final start = dateOnly(from);
    final end = dateOnly(to);
    final inRangeAppointments = appointments.where((appointment) {
      final date = dateOnly(appointment.date);
      return !date.isBefore(start) && !date.isAfter(end);
    }).toList();
    final stats = calculatePeriodStats(
      appointments: inRangeAppointments,
      manicurists: manicurists,
    );
    final manicuristsById = {
      for (final manicurist in manicurists)
        if (manicurist.id != null) manicurist.id!: manicurist,
    };

    final inRangeFixed = fixedPayments.where((payment) {
      final date = dateOnly(payment.paidOn);
      return !date.isBefore(start) && !date.isAfter(end);
    }).toList()..sort((a, b) => a.paidOn.compareTo(b.paidOn));

    final inRangeVariable = variableExpenses.where((expense) {
      final date = dateOnly(expense.spentOn);
      return !date.isBefore(start) && !date.isAfter(end);
    }).toList()..sort((a, b) => a.spentOn.compareTo(b.spentOn));

    final fixedCents = inRangeFixed.fold<int>(
      0,
      (sum, payment) => sum + payment.amountCents,
    );
    final variableCents = inRangeVariable.fold<int>(
      0,
      (sum, expense) => sum + expense.totalCents,
    );

    return BusinessFinanceReport(
      from: start,
      to: end,
      grossCents: stats.grossCents,
      paymentsReceivedCents: stats.totalPaymentsCents,
      manicuristPayCents: stats.manicuristPayMoney.cents,
      fixedExpensesCents: fixedCents,
      variableExpensesCents: variableCents,
      appointmentCount: inRangeAppointments.length,
      appointmentsWithoutManicurist: inRangeAppointments
          .where((appointment) => appointment.manicuristId == null)
          .length,
      manicurists:
          stats.byManicurist.values
              .map(
                (item) => ManicuristIncomeLine(
                  name: item.name,
                  appointments: item.count,
                  grossCents: item.grossCents,
                  percentage: item.percentage,
                  payCents: item.netCents,
                ),
              )
              .toList()
            ..sort((a, b) => b.grossCents.compareTo(a.grossCents)),
      fixedExpenses: inRangeFixed
          .map(
            (payment) => FixedExpenseReportLine(
              name: payment.expenseName.isEmpty ? '?' : payment.expenseName,
              dueDate: payment.dueDate,
              paidOn: payment.paidOn,
              amountCents: payment.amountCents,
              notes: payment.notes,
            ),
          )
          .toList(),
      variableExpenses: inRangeVariable
          .map(
            (expense) => VariableExpenseReportLine(
              name: expense.name,
              spentOn: expense.spentOn,
              amountCents: expense.totalCents,
              unitPriceCents: expense.unitPriceCents,
              quantity: expense.quantity,
              description: expense.description,
            ),
          )
          .toList(),
      incomeLines: _incomeLines(inRangeAppointments, manicuristsById),
    );
  }

  List<IncomeReportLine> _incomeLines(
    List<Appointment> appointments,
    Map<int, Manicurist> manicuristsById,
  ) {
    final lines = appointments.map((appointment) {
      final services = appointment.serviceEntries
          .map((entry) => entry.name.trim())
          .where((name) => name.isNotEmpty)
          .join(', ');
      final staffName = appointment.manicuristName.trim().isNotEmpty
          ? appointment.manicuristName.trim()
          : manicuristsById[appointment.manicuristId]?.name.trim() ?? '';
      return IncomeReportLine(
        date: appointment.date,
        clientName: appointment.clientName.trim(),
        services: services.isEmpty ? appointment.descripcion.trim() : services,
        staffName: staffName,
        billedCents: appointment.grandTotalMoney.cents,
        collectedCents: appointment.paymentsTotalMoney.cents,
      );
    }).toList();
    lines.sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      if (byDate != 0) return byDate;
      return a.clientName.toLowerCase().compareTo(b.clientName.toLowerCase());
    });
    return lines;
  }
}
