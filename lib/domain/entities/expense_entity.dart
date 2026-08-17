import 'package:equatable/equatable.dart';

class ExpenseEntity extends Equatable {
  final String id;
  final String groupId;
  final String title;
  final double amount;
  final String payerId;
  final String? creatorId; // ✅ ADDED: To track who made it
  final DateTime date;
  final String splitMethod; // 'equal', 'percentage', 'exact'
  final List<Split> splits;
  final String? categoryEmoji;
  final String? note;
  final List<String> participants;

  const ExpenseEntity({
    required this.id,
    required this.groupId,
    required this.title,
    required this.amount,
    required this.payerId,
    required this.date,
    required this.splitMethod,
    required this.splits,
    this.creatorId,
    this.categoryEmoji,
    this.note,
    this.participants = const [],
  });

  @override
  List<Object?> get props => [
        id,
        groupId,
        title,
        amount,
        payerId,
        creatorId,
        date,
        splitMethod,
        splits,
        categoryEmoji,
        note,
        participants
      ];
}
  // --- HELPERS ---

class Split extends Equatable {
  final String userId;
  final double amountOwed;
  final double? percentage;

  const Split({
    required this.userId,
    required this.amountOwed,
    this.percentage,
  });

  @override
  List<Object?> get props => [userId, amountOwed, percentage];
}