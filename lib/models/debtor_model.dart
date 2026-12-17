import 'package:debtortrack/models/balance_adjustment.dart';

enum ReminderChannel { email, whatsapp }

class DebtorModel {
  final String name;
  double amount;
  final String email;
  final String phoneNumber;
  final ReminderChannel preferredChannel;
  final int notificationId;
  final String id;
  final DateTime dueDate;
  final String note;
  bool isPaid;
  DateTime? paidAt;
  final List<BalanceAdjustment> adjustmentHistory;

  DebtorModel({
    required this.name,
    required this.amount,
    required this.email,
    this.phoneNumber = '',
    this.preferredChannel = ReminderChannel.email,
    int? notificationId,
    required this.dueDate,
    String? note,
    String? id,
    required this.isPaid,
    this.paidAt,
    List<BalanceAdjustment>? adjustmentHistory,
  }) : notificationId =
           notificationId ??
           DateTime.now().microsecondsSinceEpoch.remainder(2147483647),
       note = note ?? '',
       adjustmentHistory = adjustmentHistory ?? [],
       id = id ?? DateTime.now().microsecondsSinceEpoch.toString();

  String getStatus() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);

    if (isPaid == true) {
      return 'Paid';
    }
    if (due.isBefore(today)) {
      return 'Overdue';
    } else if (due.isAtSameMomentAs(today)) {
      return 'Due Today';
    } else {
      return 'Upcoming';
    }
  }

  String getTimelineLabel() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (isPaid) {
      if (paidAt == null) return 'Paid';

      final paymentDay = DateTime(paidAt!.year, paidAt!.month, paidAt!.day);
      final daysSincePayment = today.difference(paymentDay).inDays;

      if (daysSincePayment <= 0) return 'Paid today';
      if (daysSincePayment == 1) return 'Paid yesterday';
      if (daysSincePayment < 30) return 'Paid $daysSincePayment days ago';

      final months = daysSincePayment ~/ 30;
      if (months < 12) {
        return 'Paid $months ${months == 1 ? 'month' : 'months'} ago';
      }

      final years = daysSincePayment ~/ 365;
      return 'Paid $years ${years == 1 ? 'year' : 'years'} ago';
    }

    final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);
    final daysUntilDue = dueDay.difference(today).inDays;

    if (daysUntilDue < 0) {
      final daysOverdue = -daysUntilDue;
      return 'Overdue by $daysOverdue ${daysOverdue == 1 ? 'day' : 'days'}';
    }

    if (daysUntilDue == 0) return 'Due today';
    if (daysUntilDue == 1) return 'Due tomorrow';

    return 'Due in $daysUntilDue days';
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'amount': amount,
      'email': email,
      'phoneNumber': phoneNumber,
      'preferredChannel': preferredChannel.name,
      'notificationId': notificationId,
      'id': id,
      'dueDate': dueDate.toIso8601String(),
      'note': note,
      'isPaid': isPaid,
      'paidAt': paidAt?.toIso8601String(),
      'adjustmentHistory': adjustmentHistory
          .map((adjustment) => adjustment.toMap())
          .toList(),
    };
  }

  factory DebtorModel.fromMap(Map<String, dynamic> map) {
    return DebtorModel(
      name: map['name'],
      amount: (map['amount'] as num).toDouble(),
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      preferredChannel: ReminderChannel.values.firstWhere(
        (channel) => channel.name == map['preferredChannel'],
        orElse: () => ReminderChannel.email,
      ),
      notificationId: (map['notificationId'] as num?)?.toInt(),
      id: map['id'] as String?,
      note: map['note'] as String? ?? '',
      dueDate: DateTime.parse(map['dueDate']),
      isPaid: map['isPaid'] ?? false,
      paidAt: map['paidAt'] == null
          ? null
          : DateTime.tryParse(map['paidAt'] as String),
      adjustmentHistory: (map['adjustmentHistory'] as List<dynamic>? ?? [])
          .map(
            (entry) => BalanceAdjustment.fromMap(
              Map<String, dynamic>.from(entry as Map),
            ),
          )
          .toList(),
    );
  }
}
