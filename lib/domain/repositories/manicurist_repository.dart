import '../entities/manicurist.dart';

abstract interface class ManicuristRepository {
  Future<List<Manicurist>> getAll();

  Future<int> insert(Manicurist manicurist);

  Future<int> update(Manicurist manicurist);

  Future<int> delete(int id);
}
