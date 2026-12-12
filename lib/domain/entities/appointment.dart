import 'dart:convert';

import '../services/money.dart';
import '../services/date_only.dart';

class ServiceEntry {
  final int serviceId;
  final String name;
  final double price;

  ServiceEntry({required this.serviceId, this.name = '', required this.price});

  Map<String, dynamic> toMap() => {
    'service_id': serviceId,
    'name': name,
    'price': price,
  };

  factory ServiceEntry.fromMap(Map<String, dynamic> map) => ServiceEntry(
    serviceId: _asInt(map['service_id']),
    name: _asString(map['name']),
    price: _asDouble(map['price']),
  );

  @override
  bool operator ==(Object other) =>
      other is ServiceEntry &&
      other.serviceId == serviceId &&
      other.name == name &&
      other.price == price;

  @override
  int get hashCode => Object.hash(serviceId, name, price);
}

class PaymentEntry {
  final String method;
  final double amount;

  PaymentEntry({required this.method, required this.amount});

  Map<String, dynamic> toMap() => {'method': method, 'amount': amount};

  factory PaymentEntry.fromMap(Map<String, dynamic> map) => PaymentEntry(
    method: _asString(map['method']),
    amount: _asDouble(map['amount']),
  );

  Money get amountMoney => Money.fromDouble(amount);

  String get displayMethod => displayNameFor(method);

  static String displayNameFor(String method) {
    switch (method) {
      case 'nequi':
        return 'Nequi';
      case 'bancolombia':
        return 'Bancolombia';
      case 'daviplata':
        return 'Daviplata';
      case 'efectivo':
        return 'Efectivo';
      default:
        return method;
    }
  }

  static const List<String> allMethods = [
    'nequi',
    'bancolombia',
    'daviplata',
    'efectivo',
  ];

  static const List<String> allDisplayNames = [
    'Nequi',
    'Bancolombia',
    'Daviplata',
    'Efectivo',
  ];

  @override
  bool operator ==(Object other) =>
      other is PaymentEntry && other.method == method && other.amount == amount;

  @override
  int get hashCode => Object.hash(method, amount);
}

class Appointment {
  final int? id;
  final String clientName;
  final int? clientId;
  final String clientPhone;
  final List<ServiceEntry> serviceEntries;
  final int? manicuristId;
  final String manicuristName;
  final DateTime date;
  final double totalPrice;
  final List<PaymentEntry> payments;
  final String time;
  final double adicional;
  final String descripcion;

  Appointment({
    this.id,
    this.clientName = '',
    this.clientId,
    this.clientPhone = '',
    required this.serviceEntries,
    this.manicuristId,
    this.manicuristName = '',
    required this.date,
    required this.totalPrice,
    List<PaymentEntry>? payments,
    this.time = '',
    this.adicional = 0,
    this.descripcion = '',
  }) : payments = payments ?? [];

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'client_name': clientName,
      'client_id': clientId,
      'client_phone': clientPhone,
      'service_ids': jsonEncode(
        serviceEntries.map((entry) => entry.toMap()).toList(),
      ),
      'manicurist_id': manicuristId,
      'manicurist_name': manicuristName,
      'date': _dateToStr(date),
      'total_price': totalPrice,
      'payment_data': jsonEncode(
        payments.map((payment) => payment.toMap()).toList(),
      ),
      'time': time,
      'adicional': adicional,
      'descripcion': descripcion,
    };
  }

  /// Defensive mapper: old or partially corrupted rows are normalized instead
  /// of throwing and breaking the whole screen.
  factory Appointment.fromMap(Map<String, dynamic> map) {
    final serviceEntries = _decodeList(map['service_ids'])
        .whereType<Map>()
        .map((entry) => ServiceEntry.fromMap(Map<String, dynamic>.from(entry)))
        .toList();
    final payments = _decodeList(map['payment_data'])
        .whereType<Map>()
        .map((entry) => PaymentEntry.fromMap(Map<String, dynamic>.from(entry)))
        .toList();

    return Appointment(
      id: _asNullableInt(map['id']),
      clientName: _asString(map['client_name']),
      clientId: _asNullableInt(map['client_id']),
      clientPhone: _asString(map['client_phone']),
      serviceEntries: serviceEntries,
      manicuristId: _asNullableInt(map['manicurist_id']),
      manicuristName: _asString(map['manicurist_name']),
      date: _parseDate(map['date']),
      totalPrice: _asDouble(map['total_price']),
      payments: payments,
      time: _asString(map['time']),
      adicional: _asDouble(map['adicional']),
      descripcion: _asString(map['descripcion']),
    );
  }

  List<int> get serviceIds =>
      serviceEntries.map((entry) => entry.serviceId).toList();

  Money get totalMoney => Money.fromDouble(totalPrice);

  Money get additionalMoney => Money.fromDouble(adicional);

  Money get grandTotalMoney => totalMoney + additionalMoney;

  Money get paymentsTotalMoney =>
      payments.fold(Money.zero, (sum, payment) => sum + payment.amountMoney);

  Money get remainingMoney => grandTotalMoney - paymentsTotalMoney;

  double get grandTotal => grandTotalMoney.amount;

  double get paymentsTotal => paymentsTotalMoney.amount;

  double get remaining => remainingMoney.amount;

  /// A payment configuration is inconsistent when the user registered
  /// payments but they do not add up to the appointment total.
  bool get hasPaymentMismatch =>
      payments.isNotEmpty && remainingMoney.cents.abs() > 1;

  Appointment copyWith({
    int? id,
    String? clientName,
    int? clientId,
    bool clearClientId = false,
    String? clientPhone,
    List<ServiceEntry>? serviceEntries,
    int? manicuristId,
    bool clearManicuristId = false,
    String? manicuristName,
    DateTime? date,
    double? totalPrice,
    List<PaymentEntry>? payments,
    String? time,
    double? adicional,
    String? descripcion,
  }) {
    return Appointment(
      id: id ?? this.id,
      clientName: clientName ?? this.clientName,
      clientId: clearClientId ? null : (clientId ?? this.clientId),
      clientPhone: clientPhone ?? this.clientPhone,
      serviceEntries: serviceEntries ?? this.serviceEntries,
      manicuristId: clearManicuristId
          ? null
          : (manicuristId ?? this.manicuristId),
      manicuristName: manicuristName ?? this.manicuristName,
      date: date ?? this.date,
      totalPrice: totalPrice ?? this.totalPrice,
      payments: payments ?? this.payments,
      time: time ?? this.time,
      adicional: adicional ?? this.adicional,
      descripcion: descripcion ?? this.descripcion,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Appointment &&
      other.id == id &&
      other.clientName == clientName &&
      other.clientId == clientId &&
      other.clientPhone == clientPhone &&
      _listEquals(other.serviceEntries, serviceEntries) &&
      other.manicuristId == manicuristId &&
      other.manicuristName == manicuristName &&
      _sameDate(other.date, date) &&
      other.totalPrice == totalPrice &&
      _listEquals(other.payments, payments) &&
      other.time == time &&
      other.adicional == adicional &&
      other.descripcion == descripcion;

  @override
  int get hashCode => Object.hash(
    id,
    clientName,
    clientId,
    clientPhone,
    Object.hashAll(serviceEntries),
    manicuristId,
    manicuristName,
    date.year,
    date.month,
    date.day,
    totalPrice,
    Object.hashAll(payments),
    time,
    adicional,
    descripcion,
  );

  static String _dateToStr(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static DateTime _parseDate(dynamic value) {
    if (value is String) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) {
        return dateOnly(parsed);
      }
    }
    return DateTime(1970, 1, 1);
  }

  static bool _sameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

List<dynamic> _decodeList(dynamic raw) {
  if (raw is List) return raw;
  if (raw is String && raw.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded;
    } catch (_) {
      // Ignore malformed legacy JSON.
    }
  }
  return const [];
}

int _asInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

int? _asNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

double _asDouble(dynamic value) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value.replaceAll(',', '.')) ?? 0;
  return 0;
}

String _asString(dynamic value) {
  if (value == null) return '';
  if (value is String) return value;
  return value.toString();
}
