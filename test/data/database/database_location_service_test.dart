import 'dart:io';

import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_location_service.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/data/repositories/sqflite_client_repository.dart';
import 'package:diva_nails/domain/entities/client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late Directory tempDir;
  late Directory sourceDir;
  late Directory targetDir;
  late AppDatabase database;
  late DatabaseLocationService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempDir = await Directory.systemTemp.createTemp('diva_location_');
    sourceDir = Directory('${tempDir.path}/source');
    targetDir = Directory('${tempDir.path}/target');
    await sourceDir.create(recursive: true);
    database = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: StaticDatabasePathResolver(
        '${sourceDir.path}/diva_nails.db',
      ),
    );
    await database.initialize();
    service = DatabaseLocationService(database: database);
  });

  tearDown(() async {
    await database.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('copies the current database when moving folders', () async {
    await SqfliteClientRepository(database).insert(Client(name: 'Ana'));

    await service.prepareMigration(targetDir.path);

    final copied = File('${targetDir.path}/diva_nails.db');
    expect(await copied.exists(), isTrue);
    expect(await copied.length(), greaterThan(0));
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('customDbDir'), targetDir.path);
  });

  test('clears the custom folder when resetting to the default path', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('customDbDir', targetDir.path);

    await service.prepareMigration('');

    expect(prefs.getString('customDbDir'), isNull);
  });
}
