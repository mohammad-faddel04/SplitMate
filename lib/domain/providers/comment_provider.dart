import 'dart:async';
import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import '../entities/comment_entity.dart';
import '../interfaces/comment_repository.dart';

class CommentProvider extends ChangeNotifier {
  final CommentRepository repository;
  StreamSubscription? _commentSubscription;

  List<CommentEntity> _comments = [];
  bool _isLoading = false;
  String? _errorMessage;

  CommentProvider({required this.repository});

  // Getters
  List<CommentEntity> get comments => _comments;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // 1. Listen to Comments (Real-time)
  void listenToComments(String expenseId) {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Cancel existing subscription if moving to a different expense
    _commentSubscription?.cancel();

    _commentSubscription = repository.getCommentsForExpense(expenseId).listen(
      (data) {
        _comments = data;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = error.toString();
        _isLoading = false;
        notifyListeners();
        dev.log("Comment Stream Error: $error");
      },
    );
  }

  // 2. Add a Comment
  Future<void> addComment(CommentEntity comment) async {
    // Note: We don't set isLoading here because the stream will update the UI
    final result = await repository.addComment(comment);

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
      },
      (_) => dev.log("Comment added successfully"),
    );
  }

  // 3. Delete a Comment
  Future<void> deleteComment(String expenseId, String commentId) async {
    final result = await repository.deleteComment(expenseId, commentId);

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
      },
      (_) => dev.log("Comment deleted"),
    );
  }

  @override
  void dispose() {
    _commentSubscription?.cancel();
    super.dispose();
  }
}