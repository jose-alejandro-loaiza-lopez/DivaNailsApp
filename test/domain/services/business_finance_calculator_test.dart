import 'package:diva_nails/domain/entities/appointment.dart';
import 'package:diva_nails/domain/entities/fixed_expense_payment.dart';
import 'package:diva_nails/domain/entities/manicurist.dart';
import 'package:diva_nails/domain/entities/variable_expense.dart';
import 'package:diva_nails/domain/services/business_finance_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = BusinessFinanceCalculator();

  Appointment appointment({
    required DateTime date,
    double total = 100,
    double additional = 0,
    int? manicuristId = 1,
    List<PaymentEntry> payments = const [],
  }) {
    return Appointment(
      serviceEntries: const [],
      date: date,
      totalPrice: total,
      adicional: additional,
      manicuristId: manicuristId,
      manicuristName: manicuristId == null ? '' : 'Rosa',
      payments: payments,
    );
  }

  test('calculates net business income after manicurists and expenses', () {
    final report = calculator.calculate(
      from: DateTime(2024, 6, 1),
      to: DateTime(2024, 6, 30),
      appointments: [
        appointment(
          date: DateTime(2024, 6, 1),
          total: 100,
          additional: -10,
          payments: [PaymentEntry(method: 'efectivo', amount: 90)],
        ),
        appointment(date: DateTime(2024, 6, 2), total: 200, manicuristId: null),
        appointment(date: DateTime(2024, 7, 1), total: 999),
      ],
      manicurists: [Manicurist(id: 1, name: 'Rosa', profitPercentage: 40)],
      fixedPayments: [
        FixedExpensePayment(
          id: 1,
          fixedExpenseId: 1,
          dueDate: DateTime(2024, 6, 1),
          paidOn: DateTime(2024, 6, 2),
          amountCents: 5000,
          expenseName: 'Arriendo',
        ),
        FixedExpensePayment(
          id: 2,
          fixedExpenseId: 1,
          dueDate: DateTime(2024, 7, 1),
          paidOn: DateTime(2024, 7, 2),
          amountCents: 9000,
          expenseName: 'Arriendo',
        ),
      ],
      variableExpenses: [
        VariableExpense(
          id: 1,
          name: 'Insumos',
          amountCents: 1250,
          quantity: 2,
          spentOn: DateTime(2024, 6, 5),
        ),
        VariableExpense(
          id: 2,
          name: 'Fuera',
          amountCents: 1000,
          spentOn: DateTime(2024, 7, 5),
        ),
      ],
    );

    expect(report.grossCents, 29000);
    expect(report.appointmentCount, 2);
    expect(report.appointmentsWithoutManicurist, 1);
    expect(report.manicuristPayCents, 3600);
    expect(report.fixedExpensesCents, 5000);
    expect(report.variableExpensesCents, 2500);
    expect(report.totalExpensesMoney.cents, 7500);
    expect(report.netIncomeMoney.cents, 17900);
    expect(report.paymentsReceivedCents, 9000);
    expect(report.pendingCollectionCents, 20000);
    expect(report.collectionRate, closeTo(9000 / 29000, 0.0001));
    expect(report.totalCostsAndExpensesMoney.cents, 11100);
    expect(report.averageMonthlyGrossMoney.cents, 29000);
    expect(report.manicurists.single.name, 'Rosa');
    expect(report.netMargin, closeTo(61.72, 0.01));
    expect(report.incomeLines, hasLength(2));
    expect(report.incomeLines.first.date, DateTime(2024, 6, 1));
    expect(report.incomeLines.first.billedCents, 9000);
    expect(report.incomeLines.first.collectedCents, 9000);
    expect(report.incomeLines.first.pendingCents, 0);
    expect(report.incomeLines.last.date, DateTime(2024, 6, 2));
    expect(report.incomeLines.last.billedCents, 20000);
    expect(report.incomeLines.last.collectedCents, 0);
    expect(report.incomeLines.last.pendingCents, 20000);
    final variableLine = report.variableExpenses.single;
    expect(variableLine.amountCents, 2500);
    expect(variableLine.unitPriceCents, 1250);
    expect(variableLine.quantity, 2);
  });

  test('returns a null margin when there is no gross income', () {
    final report = calculator.calculate(
      from: DateTime(2024, 6, 1),
      to: DateTime(2024, 6, 30),
      appointments: const [],
      manicurists: const [],
      fixedPayments: const [],
      variableExpenses: [
        VariableExpense(
          id: 1,
          name: 'Insumos',
          amountCents: 1000,
          spentOn: DateTime(2024, 6, 5),
        ),
      ],
    );

    expect(report.grossCents, 0);
    expect(report.netIncomeCents, -1000);
    expect(report.netMargin, isNull);
  });
}
