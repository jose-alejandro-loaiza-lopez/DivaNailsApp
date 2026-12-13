/// Business information used by the formal income report.
class BusinessProfile {
  const BusinessProfile({
    this.legalName = '',
    this.taxId = '',
    this.representativeName = '',
    this.representativeId = '',
    this.address = '',
    this.city = '',
    this.phone = '',
    this.email = '',
    this.currencyCode = 'COP',
  });

  final String legalName;
  final String taxId;
  final String representativeName;
  final String representativeId;
  final String address;
  final String city;
  final String phone;
  final String email;
  final String currencyCode;

  bool get isReadyForPdf =>
      legalName.trim().isNotEmpty &&
      taxId.trim().isNotEmpty &&
      representativeName.trim().isNotEmpty;

  BusinessProfile copyWith({
    String? legalName,
    String? taxId,
    String? representativeName,
    String? representativeId,
    String? address,
    String? city,
    String? phone,
    String? email,
    String? currencyCode,
  }) {
    return BusinessProfile(
      legalName: legalName ?? this.legalName,
      taxId: taxId ?? this.taxId,
      representativeName: representativeName ?? this.representativeName,
      representativeId: representativeId ?? this.representativeId,
      address: address ?? this.address,
      city: city ?? this.city,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      currencyCode: currencyCode ?? this.currencyCode,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': 1,
      'legal_name': legalName,
      'tax_id': taxId,
      'representative_name': representativeName,
      'representative_id': representativeId,
      'address': address,
      'city': city,
      'phone': phone,
      'email': email,
      'currency_code': currencyCode,
    };
  }

  factory BusinessProfile.fromMap(Map<String, dynamic> map) {
    return BusinessProfile(
      legalName: (map['legal_name'] as String?) ?? '',
      taxId: (map['tax_id'] as String?) ?? '',
      representativeName: (map['representative_name'] as String?) ?? '',
      representativeId: (map['representative_id'] as String?) ?? '',
      address: (map['address'] as String?) ?? '',
      city: (map['city'] as String?) ?? '',
      phone: (map['phone'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      currencyCode: (map['currency_code'] as String?) ?? 'COP',
    );
  }
}
