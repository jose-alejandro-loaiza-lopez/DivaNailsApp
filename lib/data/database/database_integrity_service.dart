import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'app_database.dart';

class IntegrityReport {
  const IntegrityReport({
    required this.integrityStatus,
    required this.errors,
    required this.warnings,
  });

  final String integrityStatus;
  final List<String> errors;
  final List<String> warnings;

  bool get isHealthy => errors.isEmpty && integrityStatus == 'ok';
}

/// Read-only diagnostics for historical or manually edited databases.
class DatabaseIntegrityService {
  const DatabaseIntegrityService(this._database);

  final AppDatabase _database;

  Future<IntegrityReport> check() async {
    final db = await _database.database;
    final errors = <String>[];
    final warnings = <String>[];

    final integrityRows = await db.rawQuery('PRAGMA integrity_check');
    final integrityStatus = integrityRows.isEmpty
        ? 'sin resultado'
        : integrityRows.first.values.first.toString();
    if (integrityStatus != 'ok') {
      errors.add('integrity_check: $integrityStatus');
    }

    errors.addAll(
      await _orphanCounts(db, '''
        SELECT COUNT(*) AS cnt FROM appointments a
        WHERE a.client_id IS NOT NULL
          AND NOT EXISTS (SELECT 1 FROM clients c WHERE c.id = a.client_id)
      ''', 'citas con client_id huérfano'),
    );
    errors.addAll(
      await _orphanCounts(db, '''
        SELECT COUNT(*) AS cnt FROM appointments a
        WHERE a.manicurist_id IS NOT NULL
          AND NOT EXISTS (
            SELECT 1 FROM manicurists m WHERE m.id = a.manicurist_id
          )
      ''', 'citas con manicurista huérfana'),
    );
    errors.addAll(
      await _orphanCounts(db, '''
        SELECT COUNT(*) AS cnt FROM appointment_services s
        WHERE NOT EXISTS (
          SELECT 1 FROM appointments a WHERE a.id = s.appointment_id
        )
      ''', 'servicios normalizados huérfanos'),
    );
    errors.addAll(
      await _orphanCounts(db, '''
        SELECT COUNT(*) AS cnt FROM appointment_payments p
        WHERE NOT EXISTS (
          SELECT 1 FROM appointments a WHERE a.id = p.appointment_id
        )
      ''', 'pagos normalizados huérfanos'),
    );
    errors.addAll(
      await _orphanCounts(db, '''
        SELECT COUNT(*) AS cnt FROM fixed_expense_payments p
        WHERE NOT EXISTS (
          SELECT 1 FROM fixed_expenses f WHERE f.id = p.fixed_expense_id
        )
      ''', 'pagos fijos huérfanos'),
    );

    final invalidFixed = await db.rawQuery('''
      SELECT COUNT(*) AS cnt FROM fixed_expenses
      WHERE (frequency = 'weekly' AND weekly_day IS NULL)
         OR (frequency = 'biweekly' AND (
              first_pay_day IS NULL OR second_pay_day IS NULL
              OR first_pay_day = second_pay_day))
         OR (frequency = 'monthly' AND monthly_day IS NULL)
    ''');
    final invalidFixedCount = invalidFixed.first['cnt'] as int? ?? 0;
    if (invalidFixedCount > 0) {
      warnings.add(
        '$invalidFixedCount gastos fijos tienen una programación incompleta',
      );
    }

    final duplicateServices = await db.rawQuery('''
      SELECT COUNT(*) AS cnt FROM (
        SELECT appointment_id, service_id
        FROM appointment_services
        GROUP BY appointment_id, service_id
        HAVING COUNT(*) > 1
      )
    ''');
    final duplicateCount = duplicateServices.first['cnt'] as int? ?? 0;
    if (duplicateCount > 0) {
      warnings.add(
        '$duplicateCount servicios duplicados detectados en citas históricas',
      );
    }

    return IntegrityReport(
      integrityStatus: integrityStatus,
      errors: errors,
      warnings: warnings,
    );
  }

  Future<List<String>> _orphanCounts(
    DatabaseExecutor db,
    String sql,
    String label,
  ) async {
    final rows = await db.rawQuery(sql);
    final count = rows.first['cnt'] as int? ?? 0;
    return count == 0 ? const [] : ['$count $label'];
  }
}
