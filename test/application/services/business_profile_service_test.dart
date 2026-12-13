import 'package:diva_nails/application/services/business_profile_service.dart';
import 'package:diva_nails/data/database/app_database.dart';
import 'package:diva_nails/data/database/database_path_resolver.dart';
import 'package:diva_nails/data/repositories/sqflite_business_profile_repository.dart';
import 'package:diva_nails/domain/entities/business_profile.dart';
import 'package:diva_nails/domain/services/validators.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late AppDatabase database;
  late BusinessProfileService service;

  setUp(() {
    database = AppDatabase(
      factory: databaseFactoryFfi,
      pathResolver: const StaticDatabasePathResolver(inMemoryDatabasePath),
    );
    service = BusinessProfileService(
      SqfliteBusinessProfileRepository(database),
    );
  });

  tearDown(() async {
    await database.close();
  });

  test('returns an empty profile when none was saved', () async {
    final profile = await service.load();
    expect(profile.legalName, isEmpty);
    expect(profile.isReadyForPdf, isFalse);
  });

  test('normalizes and saves a valid profile', () async {
    final saved = await service.save(
      const BusinessProfile(
        legalName: '  Diva Nails SAS ',
        taxId: ' 900123 ',
        representativeName: ' Ana Pérez ',
        email: ' ana@example.com ',
        currencyCode: ' cop ',
      ),
    );

    expect(saved.legalName, 'Diva Nails SAS');
    expect(saved.email, 'ana@example.com');
    expect(saved.currencyCode, 'COP');
    expect(saved.isReadyForPdf, isTrue);
    expect((await service.load()).taxId, '900123');
  });

  test('rejects required fields and malformed email', () async {
    await expectLater(
      service.save(const BusinessProfile()),
      throwsA(isA<ValidationException>()),
    );
    await expectLater(
      service.save(
        const BusinessProfile(
          legalName: 'Diva',
          taxId: '900',
          representativeName: 'Ana',
          email: 'invalido',
        ),
      ),
      throwsA(
        isA<ValidationException>().having(
          (error) => error.message,
          'message',
          contains('correo'),
        ),
      ),
    );
  });
}
