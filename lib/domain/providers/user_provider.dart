import 'dart:async';
import 'package:flutter/material.dart';
import '../interfaces/user_repository.dart';
import '../entities/credit_card_entity.dart';
import '../entities/user_entity.dart';

class UserProvider extends ChangeNotifier {
  final UserRepository repository;

  bool _isLoading = false;
  String? _errorMessage;
  UserEntity? _currentUser; //hold user profile data
  List<CreditCardEntity> _cards = []; 

  //Subscription for real-time updates
  StreamSubscription? _userSubscription;

  final Map<String, bool> _notificationSettings = {
    'push': true, 'email': false, 'sms': false,
  };

  UserProvider({required this.repository});

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserEntity? get currentUser => _currentUser; //Getter for UI
  List<CreditCardEntity> get cards => _cards;
  Map<String, bool> get notificationSettings => _notificationSettings;

  // ---------------------------------------------------------------------------
  // Real-Time User Listener (Called by HomeShell)
  // ---------------------------------------------------------------------------
 void listenToUser(String uid) {
    _isLoading = true;
    notifyListeners();

    // 1. Fetch Cards immediately when we start listening to a user
    Future.microtask(() => loadCards());

    _userSubscription?.cancel(); 

    // 2. Listen to the stream from the repository
    _userSubscription = repository.getUserStream(uid).listen(
      (userEntity) {
        _currentUser = userEntity;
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

  // --- Update User Profile ---
  // This method allows the UI to save changes to the user's basic info
  Future<bool> updateProfile(UserEntity user) async {
    _isLoading = true;
    notifyListeners();

    final result = await repository.updateUserProfile(user);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (success) {
        _currentUser = user; // Update local state
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  // --- 1. Load Cards ---
  Future<void> loadCards() async {
    _isLoading = true;
    notifyListeners();

    // Call Repo (Repo handles finding the user)
    final result = await repository.getCards(); 

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
      },
      (cardsList) {
        _cards = List<CreditCardEntity>.from(cardsList);
        _isLoading = false;
        notifyListeners();
        if (_cards.isNotEmpty) {
          repository.updateCard(_cards.first).then((_) {
             debugPrint("✅ Auto-corrected 'hasPaymentMethods' flag");
          });
        }
      },
    );
  }

  // --- 2. Add Card ---
  Future<bool> addCard(CreditCardEntity card) async {
    _isLoading = true;
    notifyListeners();

    final result = await repository.addCard(card);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (success) {
        _cards.add(card);
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  // --- 3. Update Card ---
  Future<bool> updateCard(CreditCardEntity card) async {
    _isLoading = true;
    notifyListeners();

    final result = await repository.updateCard(card);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (success) {
        final index = _cards.indexWhere((c) => c.id == card.id);
        if (index != -1) _cards[index] = card;
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  // --- 4. Delete Card ---
  Future<bool> deleteCard(String cardId) async {
    _isLoading = true;
    notifyListeners();

    final result = await repository.deleteCard(cardId);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (success) {
        _cards.removeWhere((c) => c.id == cardId);
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  // --- 5. Notifications ---
  Future<void> getNotificationSettings() async {
    _isLoading = true;
    final result = await repository.getNotificationSettings();

    result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
      },
      (settings) {
        _notificationSettings.clear();
        _notificationSettings.addAll(settings);
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> updateNotificationSetting(String key, bool value) async {
    _notificationSettings[key] = value;
    notifyListeners();

    final result = await repository.updateNotificationSetting(key, value);
    
    result.fold(
      (failure) {
        _notificationSettings[key] = !value; // Rollback like light switch
        _errorMessage = "Failed to update setting";
        notifyListeners();
      },
      (success) => null, 
    );
  }

  // --- 6. CHECK PEER CARDS ---
  Future<bool> checkPeerHasCards(String uid) async {
    final result = await repository.userHasCards(uid);
    return result.fold((l) => false, (r) => r);
  }

  @override
  void dispose() {
    _userSubscription?.cancel(); //Cancel subscription
    super.dispose();
  }
}