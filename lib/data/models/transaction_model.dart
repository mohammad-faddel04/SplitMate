import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/transaction_entity.dart';

class TransactionModel extends TransactionEntity {
  const TransactionModel({
    required super.id,
    required super.groupId,
    required super.fromUserId,
    required super.toUserId,
    required super.amount,
    required super.date,
    super.isConfirmed,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map, String id) {
    return TransactionModel(
      id: id,
      groupId: map['groupId'] ?? '',
      fromUserId: map['fromUserId'] ?? '',
      toUserId: map['toUserId'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      date: (map['date'] as Timestamp).toDate(),
      isConfirmed: map['isConfirmed'] ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'groupId': groupId,
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'isConfirmed': isConfirmed,
    };
  }
  //convert Entity -> Model for Repository updates 
  factory TransactionModel.fromEntity(TransactionEntity entity) {
    return TransactionModel(
      id: entity.id,
      groupId: entity.groupId,
      fromUserId: entity.fromUserId,
      toUserId: entity.toUserId,
      amount: entity.amount,
      date: entity.date,
      isConfirmed: entity.isConfirmed,
    );
  }
}