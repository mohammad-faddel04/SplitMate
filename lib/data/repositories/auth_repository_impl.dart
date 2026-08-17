import 'dart:io'; // Required for File
import 'dart:typed_data';
import 'package:fpdart/fpdart.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart'; // Required for Profile Picture
import '../../domain/interfaces/auth_repository.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/failures/failures.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  AuthRepositoryImpl(this._firebaseAuth, this._firestore);

  // --- CORE AUTH (Existing) ---

  @override
  Future<Either<Failure, UserEntity>> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );
      
      final user = credential.user!;
      await user.updateDisplayName(name);

      final userModel = UserModel(
        uid: user.uid,
        email: email,
        name: name,
      );

      await _firestore.collection('users').doc(user.uid).set(userModel.toMap());

      return Right(userModel);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? 'Signup failed'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email, 
    required String password
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );
      
      final doc = await _firestore.collection('users').doc(credential.user!.uid).get();
      if (!doc.exists) {
        return const Left(ServerFailure('Profile not found. Please Sign Up to repair your account.'));
      }
      
      return Right(UserModel.fromMap(doc.data()!, doc.id));
    } on FirebaseAuthException catch (e) {
      // Custom error message for invalid credentials
      String errorMessage = 'Wrong email or password';
      
      // Check specific Firebase error codes for more detailed messaging if needed
      if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') {
        errorMessage = 'Wrong email or password';
      }
      
      return Left(AuthFailure(errorMessage));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<void> logout() async {
    await _firebaseAuth.signOut();
  }

  @override
  Future<Either<Failure, void>> sendPasswordResetEmail(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? 'Failed to send reset email'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // --- NEW IMPLEMENTATIONS (Required by Interface) ---

  @override
  Future<Either<Failure, void>> updateName(String newName) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return const Left(AuthFailure("No user logged in"));

      // 1. Update Auth Profile
      await user.updateDisplayName(newName);

      // 2. Update Firestore
      await _firestore.collection('users').doc(user.uid).update({'name': newName});

      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateEmail(String newEmail) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return const Left(AuthFailure("No user logged in"));

      // 1. Send verification to new email before updating (Firebase security)
      await user.verifyBeforeUpdateEmail(newEmail);
      
      // Note: We don't update Firestore 'email' field yet. 
      // We wait until they verify and log in again, or handle it via a Cloud Function.
      
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updatePassword({required String oldPassword, required String newPassword}) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return const Left(AuthFailure("No user logged in"));

      // 1. Re-authenticate (Required for security)
      final email = user.email!;
      final credential = EmailAuthProvider.credential(email: email, password: oldPassword);
      await user.reauthenticateWithCredential(credential);

      // 2. Update Password
      await user.updatePassword(newPassword);

      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(e.message ?? 'Password update failed'));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> updateProfilePicture(File imageFile) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return const Left(AuthFailure("No user logged in"));

      // 1. Upload to Firebase Storage
      final ref = FirebaseStorage.instance
          .ref()
          .child('user_images') 
          .child(user.uid)
          .child('profile.jpg');
      await ref.putFile(imageFile);

      // 2. Get URL
      final url = await ref.getDownloadURL();

      // 3. Update Auth Profile
      await user.updatePhotoURL(url);

      // 4. Update Firestore
      await _firestore.collection('users').doc(user.uid).update({'profilePictureUrl': url});

      return Right(url);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // ✅ NEW: Web version - accepts bytes instead of File
  @override
  Future<Either<Failure, String>> updateProfilePictureWeb(Uint8List bytes, String fileName) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return const Left(AuthFailure("No user logged in"));

      // 1. Create unique filename with timestamp to avoid overwrite issues
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final uniqueFileName = 'profile_$timestamp.jpg';

      // 2. Upload to Firebase Storage using putData for web with proper metadata
      final ref = FirebaseStorage.instance
          .ref()
          .child('user_images') 
          .child(user.uid)
          .child(uniqueFileName);
      
      // ✅ FIX: Specify contentType as image/jpeg so browser recognizes it
      await ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );

      // 3. Get URL
      final url = await ref.getDownloadURL();

      // 4. Update Auth Profile
      await user.updatePhotoURL(url);

      // 5. Update Firestore
      await _firestore.collection('users').doc(user.uid).update({'profilePictureUrl': url});

      return Right(url);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) return const Left(AuthFailure("No user logged in"));
      final uid = user.uid;

      // ---------------------------------------------------------
      // 🔒 BEST SOLUTION: SOFT DELETE (Anonymize)
      // ---------------------------------------------------------
      // We wipe personal info but keep the UID document.
      // This ensures group balances & history never break.
      await _firestore.collection('users').doc(uid).update({
        'isDeleted': true,            // Marks user as deleted so UI can grey them out
        'name': 'Deleted Member',     // Generic name for history
        'email': FieldValue.delete(), // Remove Email (Privacy)
        'phone': FieldValue.delete(), // Remove Phone (Privacy)
        'photoUrl': FieldValue.delete(), // Remove Photo
        'pushToken': FieldValue.delete(), // Stop Notifications
        'deletedAt': FieldValue.serverTimestamp(),
      });

      // Delete the Auth credentials so they can't log in again
      await user.delete();

      return const Right(null);

    } catch (e) {
      // Firebase requires a fresh login for sensitive actions like delete
      if (e.toString().contains('requires-recent-login')) {
        return const Left(AuthFailure("Please log out and log in again to delete your account."));
      }
      return Left(ServerFailure(e.toString()));
    }
  }
  @override
  Future<Either<Failure, UserEntity>> getCurrentUser() async {
    try {
      final firebaseUser = _firebaseAuth.currentUser;
      
      if (firebaseUser == null) {
        return Left(ServerFailure("No user logged in"));
      }

      // Fetch the full profile from Firestore using the UID
      final doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
      
      if (doc.exists) {
        return Right(UserModel.fromMap(doc.data()!, doc.id));
      } else {
        return Left(ServerFailure("Profile not found. Please log in again."));
      }
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
  // inside AuthRepositoryImpl

  @override
  @override
  Future<UserEntity?> getUserByEmail(String email) async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: email.trim())
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        final doc = querySnapshot.docs.first;
        // ✅ Create UserEntity from the database data
        return UserModel.fromMap(doc.data(), doc.id);
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }
}