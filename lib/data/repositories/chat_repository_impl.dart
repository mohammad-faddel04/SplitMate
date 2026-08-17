import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/interfaces/chat_repository.dart';
import '../../domain/entities/message_entity.dart';
import '../models/message_model.dart';

class ChatRepositoryImpl implements ChatRepository {
  final FirebaseFirestore _firestore;

  ChatRepositoryImpl(this._firestore);

  @override
  Stream<List<MessageEntity>> getMessages(String groupId) {
    return _firestore
        .collection('groups')
        .doc(groupId)
        .collection('messages')
        .orderBy('timestamp', descending: true) // Newest messages first
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return MessageModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  @override
  Future<void> sendMessage(String groupId, MessageEntity message) async {
    // Convert Entity to Model to Map
    final model = MessageModel(
      id: message.id,
      senderId: message.senderId,
      senderName: message.senderName,
      text: message.text,
      timestamp: message.timestamp,
      replyToId: message.replyToId,
      reactions: message.reactions,
    );

    // We use .add() so Firestore generates the ID automatically
    await _firestore
        .collection('groups')
        .doc(groupId)
        .collection('messages')
        .add(model.toMap());
  }

  // Updates the reaction map for a specific message
  // If the user already reacted with this emoji, we remove them (toggle off)
  // If they haven't, we add them (toggle on)
  Future<void> toggleReaction(String groupId, String messageId, String userId, String emoji) async {
    final docRef = _firestore
        .collection('groups')
        .doc(groupId)
        .collection('messages')
        .doc(messageId);

    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) return;

      final data = snapshot.data() as Map<String, dynamic>;
      final reactions = Map<String, dynamic>.from(data['reactions'] ?? {});
      
      final userList = List<String>.from(reactions[emoji] ?? []);

      if (userList.contains(userId)) {
        userList.remove(userId); // Untoggle
      } else {
        userList.add(userId); // Toggle
      }

      reactions[emoji] = userList;
      transaction.update(docRef, {'reactions': reactions});
    });
  }

  Future<void> deleteMessage(String groupId, String messageId) async {
    await _firestore
        .collection('groups')
        .doc(groupId)
        .collection('messages')
        .doc(messageId)
        .delete();
  }

  Future<void> editMessage(String groupId, String messageId, String newText) async {
    await _firestore
        .collection('groups')
        .doc(groupId)
        .collection('messages')
        .doc(messageId)
        .update({'text': newText});
  }
}