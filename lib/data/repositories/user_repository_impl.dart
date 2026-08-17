import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fpdart/fpdart.dart';

import '../../domain/interfaces/user_repository.dart';
import '../../domain/failures/failures.dart';
import '../../domain/entities/credit_card_entity.dart';
import '../models/credit_card_model.dart';
import '../../data/models/user_model.dart';
import '../../domain/entities/user_entity.dart';

class UserRepositoryImpl implements UserRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth; 

  // Inject both services
  UserRepositoryImpl(this._firestore, this._auth); 

  // --- INTERNAL HELPER ---
  // The Repository finds the ID. If no user, it returns null.
  String? get _uid => _auth.currentUser?.uid;

  @override
  Future<Either<Failure, List<CreditCardEntity>>> getCards() async {
    try {
      if (_uid == null) return const Left(AuthFailure("User not logged in"));

      final snapshot = await _firestore
          .collection('users')
          .doc(_uid!)
          .collection('cards')
          .get();

      final cards = snapshot.docs
          .map((doc) => CreditCardModel.fromMap(doc.data(), doc.id))
          .toList();

      return Right(cards);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addCard(CreditCardEntity card) async {
    try {
      if (_uid == null) return const Left(AuthFailure("User not logged in"));

      final cardModel = CreditCardModel.fromEntity(card);

      // 1. Add Card
      await _firestore
          .collection('users')
          .doc(_uid!)
          .collection('cards')
          .doc(card.id)
          .set(cardModel.toMap());

      // 2. Update Public Flag
      await _firestore.collection('users').doc(_uid!).update({'hasPaymentMethods': true});

      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateCard(CreditCardEntity card) async {
    try {
      if (_uid == null) return const Left(AuthFailure("User not logged in"));
      
      final cardModel = CreditCardModel.fromEntity(card);

      // 1. Update Card
      await _firestore
          .collection('users')
          .doc(_uid!)
          .collection('cards')
          .doc(card.id)
          .update(cardModel.toMap());

      // 2. Ensure Flag is True (Self-healing for migration)
      await _firestore.collection('users').doc(_uid!).update({'hasPaymentMethods': true});

      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCard(String cardId) async {
    try {
      if (_uid == null) return const Left(AuthFailure("User not logged in"));

      // 1. Delete Card
      await _firestore
          .collection('users')
          .doc(_uid!)
          .collection('cards')
          .doc(cardId)
          .delete();

      // 2. Check remaining cards to update flag
      final snapshot = await _firestore
          .collection('users')
          .doc(_uid!)
          .collection('cards')
          .limit(1)
          .get(); // We can query our own cards safely

      final hasCards = snapshot.docs.isNotEmpty;
      await _firestore.collection('users').doc(_uid!).update({'hasPaymentMethods': hasCards});

      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Map<String, bool>>> getNotificationSettings() async {
    try {
      if (_uid == null) return const Left(AuthFailure("User not logged in"));
      
      final doc = await _firestore.collection('users').doc(_uid!).get();
      if (doc.exists && doc.data()!.containsKey('notifications')) {
        return Right(Map<String, bool>.from(doc.data()!['notifications']));
      }
      return const Right({'push': true, 'email': false, 'sms': false});
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateNotificationSetting(String key, bool value) async {
    try {
      if (_uid == null) return const Left(AuthFailure("User not logged in"));

      await _firestore.collection('users').doc(_uid!).set({
        'notifications': {key: value}
      }, SetOptions(merge: true));
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateUserProfile(UserEntity user) async {
    try {
      if (_uid == null) return const Left(AuthFailure("User not logged in"));
      final userModel = UserModel.fromEntity(user);
      await _firestore
          .collection('users')
          .doc(_uid!) // Fixed: Added '!' for safety
          .update(userModel.toMap());

      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  //REQUIRED FOR HOME SCREEN LIVE UPDATES ---
  @override
  Stream<UserEntity> getUserStream(String uid) {
    return _firestore
        .collection('users')
        .doc(uid)
        .snapshots()
        .map((doc) {
          if (doc.exists && doc.data() != null) {
            return UserModel.fromMap(doc.data()!, doc.id);
          } else {
            throw Exception("User data not found");
          }
        });
  }

  @override
  Future<Either<Failure, bool>> userHasCards(String uid) async {
    try {
      // ✅ FIX: Check PUBLIC flag instead of private sub-collection
      final doc = await _firestore.collection('users').doc(uid).get();
      final data = doc.data();
      
      if (data != null && data.containsKey('hasPaymentMethods')) {
        return Right(data['hasPaymentMethods'] == true);
      }
      return const Right(false); // Default to false if flag is missing
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}