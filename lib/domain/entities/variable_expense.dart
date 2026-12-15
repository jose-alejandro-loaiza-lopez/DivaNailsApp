import '../services/date_only.dart';
import '../services/money.dart';

/// A one-off expense such as spa supplies.
///
/// [amountCents] stores the unit price. When more than one unit is bought,
/// [quantity] multiplies it to obtain [totalCents]. Rows created before the
/// quantity column existed default to one unit, so the stored amount remains
/// the total for them.
class VariableExpense {
  const VariableExpense({
    this.id,
    required this.name,
    this.description = '',
    required this.amountCents,
    this.quantity = 1,
    required this.spentOn,
    this.createdAt,
  });

  final int? id;
  final String name;
  final String description;
  final int amountCents;
  final int quantity;
  final DateTime spentOn;
  final DateTime? createdAt;

  Money get unitPriceMoney => Money.fromCents(amountCents);

  double get unitPrice => unitPriceMoney.amount;

  /// Alias kept for older callers that treated the stored amount as the price.
  int get unitPriceCents => amountCents;

  Money get totalMoney => Money.fromCents(totalCents);

  double get total => totalMoney.amount;

  int get totalCents => amountCents * quantity;

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'amount_cents': amountCents,
      'quantity': quantity,
      'spent_on': formatIsoDate(spentOn),
    };
  }

  factory VariableExpense.fromMap(Map<String, dynamic> map) {
    final quantity = (map['quantity'] as num?)?.toInt() ?? 1;
    return VariableExpense(
      id: map['id'] as int?,
      name: (map['name'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      amountCents: (map['amount_cents'] as num?)?.toInt() ?? 0,
      quantity: quantity < 1 ? 1 : quantity,
      spentOn: parseIsoDate(map['spent_on']),
      createdAt: parseStoredTimestamp(map['created_at']),
    );
  }

  VariableExpense copyWith({
    int? id,
    String? name,
    String? description,
    int? amountCents,
    int? quantity,
    DateTime? spentOn,
    DateTime? createdAt,
  }) {
    return VariableExpense(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      amountCents: amountCents ?? this.amountCents,
      quantity: quantity ?? this.quantity,
      spentOn: spentOn ?? this.spentOn,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
