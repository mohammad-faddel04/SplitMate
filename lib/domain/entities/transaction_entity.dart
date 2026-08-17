import 'package:equatable/equatable.dart';

class TransactionEntity extends Equatable {
  final String id;
  final String groupId;
  final String fromUserId;
  final String toUserId;
  final double amount;
  final DateTime date;
  final bool isConfirmed;

  const TransactionEntity({
    required this.id,
    required this.groupId,
    required this.fromUserId,
    required this.toUserId,
    required this.amount,
    required this.date,
    this.isConfirmed = false,
  });

  @override
  List<Object?> get props => [id, groupId, fromUserId, toUserId, amount, date, isConfirmed];
}