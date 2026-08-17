import 'dart:async';
import 'package:flutter/material.dart';
import '../entities/message_entity.dart';
import '../interfaces/chat_repository.dart';
import '../../data/repositories/chat_repository_impl.dart'; 

class ChatProvider extends ChangeNotifier {
  final ChatRepository repository;
  StreamSubscription? _chatSubscription;

  List<MessageEntity> _messages = [];
  bool _isLoading = false;

  ChatProvider({required this.repository});

  List<MessageEntity> get messages => _messages;//return private message so i dont do by mistake to erase all the message
  bool get isLoading => _isLoading;

  // We start listening to the backend stream here so the UI updates instantly
  void listenToMessages(String groupId) {
    _isLoading = true;
    notifyListeners();

    _chatSubscription?.cancel();
    _chatSubscription = repository.getMessages(groupId).listen((data) {
      _messages = data;
      _isLoading = false;
      notifyListeners();
    });
  }

  // I updated this to accept the optional replyToId
  Future<void> sendMessage(String groupId, String text, String userId, String userName, {String? replyToId}) async {
    if (text.trim().isEmpty) return;

    final newMessage = MessageEntity(
      id: '', // Firestore generates this
      senderId: userId,
      senderName: userName,
      text: text.trim(),
      timestamp: DateTime.now(),
      replyToId: replyToId,
      reactions: {}, // Start with empty reactions
    );

    await repository.sendMessage(groupId, newMessage);
    debugPrint("SplitMate Log: MESSAGE SENT SUCCESSFULLY");
  }

  // Methods to handle reactions and edits
  Future<void> toggleReaction(String groupId, String messageId, String userId, String emoji) async {
    if (repository is ChatRepositoryImpl) {
      await (repository as ChatRepositoryImpl).toggleReaction(groupId, messageId, userId, emoji);
    }
  }

  Future<void> deleteMessage(String groupId, String messageId) async {
     if (repository is ChatRepositoryImpl) {
      await (repository as ChatRepositoryImpl).deleteMessage(groupId, messageId);
    }
  }

  Future<void> editMessage(String groupId, String messageId, String newText) async {
     if (repository is ChatRepositoryImpl) {
      await (repository as ChatRepositoryImpl).editMessage(groupId, messageId, newText);
    }
  }

  @override
  void dispose() {//dispose the subscription when the widget is disposed so when i leave
  //the chat screen the subscription is cancelled and the memory is freed no memory leaks
    _chatSubscription?.cancel();
    super.dispose();
  }
}