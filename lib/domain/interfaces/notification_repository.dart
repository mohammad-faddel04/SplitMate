import 'package:fpdart/fpdart.dart';
import '../entities/notification_entity.dart';
import '../failures/failures.dart';

abstract class NotificationRepository {
  // Ask user for permission to send push notifications
  Future<Either<Failure, bool>> requestPermission();

  // Get the device token (needed for Firebase Cloud Messaging)
  Future<Either<Failure, String?>> getDeviceToken();

  // Mark a notification as read
 Future<Either<Failure, void>> markAsRead(String userId, String notificationId);

  // Listen to user's notifications
  Stream<List<NotificationEntity>> getUserNotifications(String userId);
  Future<Either<Failure, void>> addNotification(String userId, NotificationEntity notification);
}