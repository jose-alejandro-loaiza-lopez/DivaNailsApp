import '../../domain/entities/manicurist.dart';
import '../../domain/repositories/manicurist_repository.dart';
import '../../domain/services/validators.dart';

class ManicuristService {
  const ManicuristService(this._repository);

  final ManicuristRepository _repository;

  Future<List<Manicurist>> load() => _repository.getAll();

  /// Creates or updates depending on [current].
  Future<void> save({
    Manicurist? current,
    required String name,
    required String profitInput,
  }) async {
    final normalizedName = InputValidators.requireManicuristName(name);
    final profit = InputValidators.requireProfitPercentage(profitInput);

    if (current == null) {
      await _repository.insert(
        Manicurist(name: normalizedName, profitPercentage: profit),
      );
    } else {
      final updated = current.copyWith(
        name: normalizedName,
        profitPercentage: profit,
      );
      if (updated == current) return;
      await _repository.update(updated);
    }
  }

  Future<void> delete(int id) => _repository.delete(id);
}
