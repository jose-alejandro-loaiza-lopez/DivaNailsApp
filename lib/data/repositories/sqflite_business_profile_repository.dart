import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../domain/entities/business_profile.dart';
import '../../domain/repositories/business_profile_repository.dart';
import '../database/app_database.dart';

class SqfliteBusinessProfileRepository implements BusinessProfileRepository {
  const SqfliteBusinessProfileRepository(this._database);

  final AppDatabase _database;

  @override
  Future<BusinessProfile?> get() async {
    final db = await _database.database;
    final rows = await db.query('business_profile', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return null;
    return BusinessProfile.fromMap(rows.first);
  }

  @override
  Future<void> save(BusinessProfile profile) async {
    final db = await _database.database;
    final map = Map<String, dynamic>.from(profile.toMap())
      ..['updated_at'] = DateTime.now().toUtc().toIso8601String();
    await db.insert(
      'business_profile',
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
