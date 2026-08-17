import 'package:equatable/equatable.dart';

class MessageEntity extends Equatable {
  final String id;
  final String senderId;
  final String senderName;
  final String text;
  final DateTime timestamp;
  final String? replyToId;
  final Map<String, List<String>> reactions;

  const MessageEntity({
    required this.id,
    required this.senderId,
    required this.senderName,
    required this.text,
    required this.timestamp,
    this.replyToId,
    this.reactions = const {},
  });

  @override
  List<Object?> get props => [id, senderId, senderName, text, timestamp];
}