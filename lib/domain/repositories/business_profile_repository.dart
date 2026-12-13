import '../entities/business_profile.dart';

abstract interface class BusinessProfileRepository {
  Future<BusinessProfile?> get();

  Future<void> save(BusinessProfile profile);
}
