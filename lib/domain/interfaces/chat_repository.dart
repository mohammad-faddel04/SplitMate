import '../entities/message_entity.dart';

abstract class ChatRepository {
  // Listen to live messages in a specific group
  Stream<List<MessageEntity>> getMessages(String groupId);

  // Send a new message
  Future<void> sendMessage(String groupId, MessageEntity message);
}