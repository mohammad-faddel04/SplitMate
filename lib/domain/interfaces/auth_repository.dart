import 'dart:io';
import 'dart:typed_data';
import 'package:fpdart/fpdart.dart';
import '../entities/user_entity.dart';
import '../failures/failures.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, void>> sendPasswordResetEmail(String email);
  
  Future<void> logout();

  // Used by updateName() in Provider
  Future<Either<Failure, void>> updateName(String newName);

  // Used by updateEmail() in Provider
  Future<Either<Failure, void>> updateEmail(String newEmail);

  // Used by updatePassword() in Provider
  Future<Either<Failure, void>> updatePassword({
    required String oldPassword, 
    required String newPassword
  });

  // Used by updateProfilePicture() in Provider - Returns the new URL
  Future<Either<Failure, String>> updateProfilePicture(File imageFile);

  // Web version - accepts bytes instead of File
  Future<Either<Failure, String>> updateProfilePictureWeb(Uint8List bytes, String fileName);

  // Used by deleteAccount() in Provider
  Future<Either<Failure, void>> deleteAccount();
  Future<Either<Failure, UserEntity>> getCurrentUser();
  Future<UserEntity?> getUserByEmail(String email);
}