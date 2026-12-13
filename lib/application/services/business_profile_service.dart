import '../../domain/entities/business_profile.dart';
import '../../domain/repositories/business_profile_repository.dart';
import '../../domain/services/validators.dart';

class BusinessProfileService {
  const BusinessProfileService(this._repository);

  final BusinessProfileRepository _repository;

  Future<BusinessProfile> load() async =>
      await _repository.get() ?? const BusinessProfile();

  Future<BusinessProfile> save(BusinessProfile profile) async {
    var normalized = profile.copyWith(
      legalName: profile.legalName.trim(),
      taxId: profile.taxId.trim(),
      representativeName: profile.representativeName.trim(),
      representativeId: profile.representativeId.trim(),
      address: profile.address.trim(),
      city: profile.city.trim(),
      phone: profile.phone.trim(),
      email: profile.email.trim(),
      currencyCode: profile.currencyCode.trim().toUpperCase(),
    );
    if (normalized.currencyCode.isEmpty) {
      normalized = normalized.copyWith(currencyCode: 'COP');
    }
    if (normalized.legalName.isEmpty) {
      throw const ValidationException('El nombre legal es obligatorio');
    }
    if (normalized.taxId.isEmpty) {
      throw const ValidationException('El NIT o identificación es obligatorio');
    }
    if (normalized.representativeName.isEmpty) {
      throw const ValidationException(
        'El nombre del representante es obligatorio',
      );
    }
    final email = normalized.email;
    if (email.isNotEmpty &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      throw const ValidationException('El correo no es válido');
    }
    await _repository.save(normalized);
    return normalized;
  }
}
