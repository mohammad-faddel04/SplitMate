import 'dart:async'; // Required for StreamSubscription
import 'dart:developer' as dev;
import 'package:flutter/material.dart';
import '../entities/notification_entity.dart';
import '../interfaces/notification_repository.dart';

class NotificationProvider extends ChangeNotifier {
  final NotificationRepository repository;
  StreamSubscription? _notificationSubscription;

  List<NotificationEntity> _notifications = [];
  bool _isLoading = false;
  String? _errorMessage;

  NotificationProvider({required this.repository});

  List<NotificationEntity> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // 1. Initialize (Request Permission + Start Listening)
  void init(String userId) async {
    await requestPermission();
    listenToNotifications(userId);
  }

  // 2. Request Permission (Ask user to allow alerts)
  Future<void> requestPermission() async {
    final result = await repository.requestPermission();
    
    result.fold(
      (failure) => dev.log("Notification Permission Failed: ${failure.message}"),
      (isGranted) {
        if (isGranted) {
          // If granted, let's print the token to console (useful for testing)
          _logDeviceToken(); 
        }
      },
    );
  }

  // Helper to debug token
  Future<void> _logDeviceToken() async {
    final result = await repository.getDeviceToken();
    result.fold(
      (failure) => null, 
      (token) => dev.log("FCM Token: $token"), // i can copy this token to test in Firebase Console
    );
  }

  // 3. Listen to Notifications (Real-time Stream)
  void listenToNotifications(String userId) {
    _isLoading = true;
    notifyListeners();

    _notificationSubscription?.cancel();

    _notificationSubscription = repository.getUserNotifications(userId).listen(
      (data) {
        _notifications = data;
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _errorMessage = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  // 4. Mark as Read
  Future<void> markAsRead(String userId, String notificationId) async {
    // Optimistic Update: Update UI immediately before server responds
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      
    }

    final result = await repository.markAsRead(userId, notificationId);

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
      },
      (_) {
        
      },
    );
  }

  // 5. Add Notification
  // Added to allow the app to send notifications to the user's private sub-collection
  Future<void> addNotification(String userId, NotificationEntity notification) async {
    final result = await repository.addNotification(userId, notification);

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        notifyListeners();
      },
      (_) => dev.log("Notification added successfully"),
    );
  }

  @override
  void dispose() {
    _notificationSubscription?.cancel();
    super.dispose();
  }
}