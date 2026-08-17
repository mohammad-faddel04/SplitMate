import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../entities/user_entity.dart';
import '../interfaces/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository repository;


  UserEntity? _currentUser;//hold:who is logged in (alice).null if no one is logged in
  bool _isLoading = false;//holds: am i busy loading
  String? _errorMessage;//hold did something go wrong

  AuthProvider({required this.repository});

  UserEntity? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // --- 1. CORE AUTH (Sign Up, Login, Logout) ---

  // Helper to check if a user is already logged in on app start
  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    final result = await repository.getCurrentUser();
    
    result.fold(
      (failure) => _currentUser = null,//no saved user found in the db
      (user) => _currentUser = user,//user found in the db
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> signUp(String name, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await repository.signUp(name: name, email: email, password: password);

    return result.fold(
      (failure) {
        _isLoading = false;
        _errorMessage = failure.message;
        notifyListeners(); // Tell UI: "Redraw! Show the error message!"
        return false; // Tell UI Logic: "Navigation failed."
      },
      (user) {
        _currentUser = user;
        _isLoading = false;
        notifyListeners();// Tell UI: "Redraw! We are logged in!"
        return true; // Tell UI Logic: "Navigate to Home Screen now!"
      },
    );
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await repository.login(email: email, password: password);

    return result.fold(
      (failure) {
        _isLoading = false;
        _errorMessage = failure.message;
        notifyListeners();
        return false;
      },
      (user) {
        _currentUser = user;
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  Future<void> logout() async {
    await repository.logout();
    _currentUser = null;
    notifyListeners();
  }

  Future<bool> sendPasswordResetEmail(String email) async {
    _isLoading = true;
    notifyListeners();

    final result = await repository.sendPasswordResetEmail(email);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (success) {
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  // --- 2. PROFILE MANAGEMENT (Delegated to Repository) ---

  Future<bool> updateName(String newName) async {
    _isLoading = true;
    notifyListeners();

    // We pass the task to the repository
    final result = await repository.updateName(newName);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (success) {
        // Update local state immediately for UI responsiveness
        if (_currentUser != null) {
          _currentUser = _currentUser!.copyWith(name: newName);
        }
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> updateEmail(String newEmail) async {
    _isLoading = true;
    notifyListeners();

    final result = await repository.updateEmail(newEmail);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (success) {
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> updatePassword(String oldPassword, String newPassword) async {
    _isLoading = true;
    notifyListeners();

    final result = await repository.updatePassword(oldPassword: oldPassword, newPassword: newPassword);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (success) {
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> updateProfilePicture(File imageFile) async {
    _isLoading = true;
    notifyListeners();

    final result = await repository.updateProfilePicture(imageFile);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (newUrl) {
        // Update local entity with the new URL returned from Repo
        if (_currentUser != null) {
          _currentUser = _currentUser!.copyWith(profilePictureUrl: newUrl);
        }
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  //Web version of updateProfilePicture (accepts bytes instead of File)
  Future<bool> updateProfilePictureWeb(Uint8List bytes, String fileName) async {
    _isLoading = true;
    notifyListeners();

    final result = await repository.updateProfilePictureWeb(bytes, fileName);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (newUrl) {
        // Update local entity with the new URL returned from Repo
        if (_currentUser != null) {
          _currentUser = _currentUser!.copyWith(profilePictureUrl: newUrl);
        }
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> deleteAccount() async {
    _isLoading = true;
    notifyListeners();

    final result = await repository.deleteAccount();

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (success) {
        _currentUser = null;
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }
  Future<UserEntity?> findUserByEmail(String email) async {
    return await repository.getUserByEmail(email);
  }
}