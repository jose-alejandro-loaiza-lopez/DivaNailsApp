import '../services/date_only.dart';
import '../services/money.dart';

/// A one-off expense such as spa supplies.
class VariableExpense {
  const VariableExpense({
    this.id,
    required this.name,
    this.description = '',
    required this.amountCents,
    required this.spentOn,
    this.createdAt,
  });

  final int? id;
  final String name;
  final String description;
  final int amountCents;
  final DateTime spentOn;
  final DateTime? createdAt;

  Money get amountMoney => Money.fromCents(amountCents);

  double get amount => amountMoney.amount;

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'amount_cents': amountCents,
      'spent_on': formatIsoDate(spentOn),
    };
  }

  factory VariableExpense.fromMap(Map<String, dynamic> map) {
    return VariableExpense(
      id: map['id'] as int?,
      name: (map['name'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      amountCents: (map['amount_cents'] as num?)?.toInt() ?? 0,
      spentOn: parseIsoDate(map['spent_on']),
      createdAt: parseStoredTimestamp(map['created_at']),
    );
  }

  VariableExpense copyWith({
    int? id,
    String? name,
    String? description,
    int? amountCents,
    DateTime? spentOn,
    DateTime? createdAt,
  }) {
    return VariableExpense(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      amountCents: amountCents ?? this.amountCents,
      spentOn: spentOn ?? this.spentOn,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
