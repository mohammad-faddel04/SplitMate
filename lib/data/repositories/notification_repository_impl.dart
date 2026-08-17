import 'package:fpdart/fpdart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../../domain/interfaces/notification_repository.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/failures/failures.dart';
import '../models/notification_model.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  final FirebaseFirestore _firestore;
  final FirebaseMessaging _firebaseMessaging;

  NotificationRepositoryImpl(this._firestore, this._firebaseMessaging);

  @override
  Future<Either<Failure, bool>> requestPermission() async {
    try {
      NotificationSettings settings = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        return const Right(true);
      } else {
        return const Left(PermissionFailure("User declined notifications"));
      }
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String?>> getDeviceToken() async {
    try {
      final token = await _firebaseMessaging.getToken();
      return Right(token);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> markAsRead(String userId, String notificationId) async {
    try {
      // ✅ FIXED: Path updated to sub-collection
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .doc(notificationId)
          .update({'isRead': true});
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
Stream<List<NotificationEntity>> getUserNotifications(String userId) {
  return _firestore
      .collection('users')          // 1. Go to users
      .doc(userId)                 // 2. Find the specific user
      .collection('notifications') // 3. Open THEIR notifications
      .orderBy('timestamp', descending: true)
      .snapshots()
      .map((snapshot) {
        return snapshot.docs
            .map((doc) => NotificationModel.fromMap(doc.data(), doc.id))
            .toList();
      });
}
@override
  Future<Either<Failure, void>> addNotification(String userId, NotificationEntity notification) async {
    try {
      final model = NotificationModel.fromEntity(notification);
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('notifications')
          .add(model.toMap());
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}