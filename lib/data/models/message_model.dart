import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/message_entity.dart';

class MessageModel extends MessageEntity {
  const MessageModel({
    required super.id,
    required super.senderId,
    required super.senderName,
    required super.text,
    required super.timestamp,
    super.replyToId,
    super.reactions,
  });

  // We convert the raw map from the database into our usable Model object
  factory MessageModel.fromMap(Map<String, dynamic> map, String id) {
    // Helper to parse the reactions map correctly from Firestore data
    Map<String, List<String>> parsedReactions = {};
    if (map['reactions'] != null) {
      final rawMap = map['reactions'] as Map<String, dynamic>;
      rawMap.forEach((emoji, users) {
        parsedReactions[emoji] = List<String>.from(users as List);
      });
    }

    return MessageModel(
      id: id,
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? 'Unknown',
      text: map['text'] ?? '',
      // Safe conversion of Firestore Timestamp to DateTime
      timestamp: (map['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      replyToId: map['replyToId'], // Can be null
      reactions: parsedReactions,
    );
  }

  // We convert our Model object back into a map to save it to the database
  Map<String, dynamic> toMap() {
    return {
      'senderId': senderId,
      'senderName': senderName,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
      'replyToId': replyToId,
      'reactions': reactions,
    };
  }
}