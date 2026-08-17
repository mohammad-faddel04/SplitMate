import 'package:equatable/equatable.dart';

class CommentEntity extends Equatable {
  final String id;
  final String expenseId;
  final String userId;
  final String userName;
  final String content;
  final DateTime timestamp;

  const CommentEntity({
    required this.id,
    required this.expenseId,
    required this.userId,
    required this.userName,
    required this.content,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [id, expenseId, userId, userName, content, timestamp];
}