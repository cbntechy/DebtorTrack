enum BalanceAdjustmentType { debtAdded, paymentReceived }

class BalanceAdjustment {
  final String id;
  final BalanceAdjustmentType type;
  final String note;
  final DateTime date;
  final double balanceAfter;
  final  double amount;


  BalanceAdjustment({String? id, required this.type, required this.note, required this.date, required this.balanceAfter, required this.amount}): id = id ?? DateTime.now().microsecondsSinceEpoch.toString();

   Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.name,
      'amount': amount,
      'note': note,
      'date': date.toIso8601String(),
      'balanceAfter': balanceAfter,
    };
  }

  factory BalanceAdjustment.fromMap(Map<String, dynamic> map) {
    return BalanceAdjustment(
      id: map['id'] as String?,
      type: BalanceAdjustmentType.values.firstWhere(
        (type) => type.name == map['type'],
        orElse: () => BalanceAdjustmentType.debtAdded,
      ),
      amount: (map['amount'] as num).toDouble(),
      note: map['note'] as String? ?? '',
      date: DateTime.parse(map['date'] as String),
      balanceAfter: (map['balanceAfter'] as num).toDouble(),
    );
  }
}

