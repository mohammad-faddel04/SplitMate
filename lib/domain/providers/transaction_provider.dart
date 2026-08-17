import 'package:flutter/material.dart';
import '../entities/transaction_entity.dart';
import '../entities/notification_entity.dart';
import '../interfaces/transaction_repository.dart';
import '../interfaces/notification_repository.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionRepository repository;
  final NotificationRepository notificationRepository;

  bool _isLoading = false;
  String? _errorMessage;

  // Constructor
  TransactionProvider({
    required this.repository,
    required this.notificationRepository,
  });

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<bool> recordPaymentAndNotify({
    required String groupId,
    required String fromUserId,
    required String fromUserName, 
    required String toUserId,
    required double amount,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final transaction = TransactionEntity(
      id: '', 
      groupId: groupId,
      fromUserId: fromUserId,
      toUserId: toUserId,
      amount: amount,
      date: DateTime.now(),
      isConfirmed: true, 
    );

    // 1. Create the Transaction record
    final result = await repository.createTransaction(transaction);

    return result.fold(
      (failure) {
        _isLoading = false;
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (_) async {
        // 2. Send Notification to the recipient (toUserId)
        // This puts the notification in the recipient's private sub-collection
        final notification = NotificationEntity(
          id: '', // Firebase generates this
          userId: toUserId,
          title: 'Payment Received',
          body: '$fromUserName paid you ${amount.toStringAsFixed(2)}',
          timestamp: DateTime.now(),
          isRead: false,
          type: 'payment',
          relatedId: groupId,
        );

        //  Now using the notification variable by calling the repository
        // We await this to ensure the operation completes 
        await notificationRepository.addNotification(toUserId, notification);

        _isLoading = false;
        notifyListeners();
        return true; 
      },
    );
  }
}