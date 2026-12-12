import 'dart:io';

import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_backup_service.dart';
import 'package:diva_nails/data/database/database_failure_log.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/data/repositories/sqflite_client_repository.dart';
import 'package:diva_nails/domain/entities/client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  test('creates and verifies a consistent weekday backup', () async {
    final directory = await Directory.systemTemp.createTemp('diva_backup_');
    final databasePath = '${directory.path}/diva_nails.db';
    final database = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: StaticDatabasePathResolver(databasePath),
    );
    addTearDown(() async {
      await database.close();
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    });

    await SqfliteClientRepository(
      database,
    ).insert(Client(name: 'Ana', phone: '300'));
    final service = DatabaseBackupService(
      database: database,
      clock: () => DateTime(2024, 6, 3, 12),
    );

    await service.backupIfNewDay();

    final backupPath = '${directory.path}/Backups/diva_nails_lunes.db';
    expect(await File(backupPath).exists(), isTrue);
    await database.verifyIntegrity(backupPath);

    final backupDb = await databaseFactoryFfi.openDatabase(
      backupPath,
      options: OpenDatabaseOptions(readOnly: true),
    );
    addTearDown(backupDb.close);
    final clients = await backupDb.query('clients');
    expect(clients, hasLength(1));
    expect(clients.single['name'], 'Ana');
  });

  test('restores a backup and keeps a safety copy', () async {
    final directory = await Directory.systemTemp.createTemp('diva_restore_');
    final targetPath = '${directory.path}/diva_nails.db';
    final sourcePath = '${directory.path}/source.db';
    final target = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: StaticDatabasePathResolver(targetPath),
    );
    final source = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: StaticDatabasePathResolver(sourcePath),
    );
    addTearDown(() async {
      await target.close();
      await source.close();
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    });

    await SqfliteClientRepository(target).insert(Client(name: 'Actual'));
    await SqfliteClientRepository(source).insert(Client(name: 'Restaurado'));
    await source.close();

    final service = DatabaseBackupService(database: target);
    await service.restoreFromFile(sourcePath);

    final clients = await SqfliteClientRepository(target).getAll();
    expect(clients.single.name, 'Restaurado');
    expect(await File('$targetPath.before_restore.db').exists(), isTrue);
    await target.verifyIntegrity(targetPath);
  });

  test('writes restore failures to the persistent log file', () async {
    final directory = await Directory.systemTemp.createTemp('diva_log_');
    addTearDown(() async {
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    });
    final database = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: StaticDatabasePathResolver(
        '${directory.path}/diva_nails.db',
      ),
    );
    final logPath = '${directory.path}/logs/errors.log';
    final service = DatabaseBackupService(
      database: database,
      failureLog: DatabaseFailureLog(
        database: database,
        pathOverride: logPath,
        clock: () => DateTime(2024, 6, 3, 12),
      ),
    );

    await expectLater(
      service.restoreFromFile('${directory.path}/no_existe.db'),
      throwsA(isA<StateError>()),
    );

    expect(service.lastFailureOperation, 'restoreFromFile');
    expect(service.lastFailureMessage, contains('no existe'));
    final log = await File(logPath).readAsString();
    expect(log, contains('operation: restoreFromFile'));
    expect(log, contains('La copia seleccionada no existe'));
  });
}
