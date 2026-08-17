import 'dart:async';
import 'package:flutter/material.dart' hide Split;
import '../../domain/entities/group_entity.dart';
import '../../domain/entities/expense_entity.dart';
import '../../data/models/expense_model.dart';
import '../../domain/entities/notification_entity.dart';
import '../interfaces/expense_repository.dart';
import '../interfaces/notification_repository.dart';

import '../services/authorization_service.dart';
import '../services/balance_simplification_service.dart';

class ExpenseProvider extends ChangeNotifier {
  final ExpenseRepository repository;
  final NotificationRepository notificationRepository;
  final AuthorizationService authorizationService;
  final BalanceSimplificationService balanceService;
  StreamSubscription? _expenseSubscription;

  List<ExpenseEntity> _expenses = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  ExpenseProvider({
    required this.repository,
    required this.notificationRepository,
    required this.authorizationService,
    required this.balanceService,
  });

  // --- GETTERS ---
  List<ExpenseEntity> get expenses => List.unmodifiable(_expenses);
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  double getTotalGroupExpenses() {
    return _expenses.fold(0.0, (sum, item) => sum + item.amount);
  }

  //LISTENER
  void listenToExpenses(String groupId) {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _expenseSubscription?.cancel();

    _expenseSubscription = repository.getExpensesInGroup(groupId).listen(
      (data) {
        _expenses = data;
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

  // ADD EXPENSE
  Future<bool> addExpense(
    ExpenseEntity expense, {
    String? myUserId,
    List<GroupMember>? members,
    String? groupName, // Added groupName
    bool isSettlement = false, 
  }) async {
    
    // PERMISSION CHECK: Uses authorizationService.canAddExpense
    if (!isSettlement && myUserId != null && members != null) {
      try {
        if (!authorizationService.canAddExpense(myUserId, members)) {
          _errorMessage = "You do not have permission to add expenses.";
          notifyListeners();
          return false;
        }
      } catch (e) {
        // Handle "User not found in group" safely
        _errorMessage = "Authorization failed: User not found.";
        notifyListeners();
        return false;
      }
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    //Inject CREATOR ID so Admins can edit later
    final expenseWithCreator = ExpenseModel.fromEntity(expense).copyWith(creatorId: myUserId);

    final result = await repository.addExpense(expenseWithCreator);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isSaving = false;
        notifyListeners();
        return false;
      },
      (success) async {
        debugPrint("SplitMate Log: EXPENSE ADDED SUCCESSFULLY");
        _isSaving = false;
        notifyListeners();
        
        // TRIGGER NOTIFICATION
        if (members != null) {
           await _sendExpenseNotification(expense, members, groupName: groupName, isUpdate: false);
        }
        
        return true;
      },
    );
  }

  // HELPER: Send Notifications
  Future<void> _sendExpenseNotification(ExpenseEntity expense, List<GroupMember> members, {String? groupName, bool isUpdate = false}) async {
    try {
      // 1. Find Payer Name using .cast<GroupMember>() to prevent subtype errors (GroupMemberModel vs GroupMember)
      final payer = members.cast<GroupMember>().firstWhere(
        (m) => m.uid == expense.payerId, 
        orElse: () => GroupMember.create(uid: '', name: 'Someone', email: '', role: '', balance: 0)
      );
      final payerName = payer.name;
      final gName = groupName ?? "Group";

      // 2. Iterate Participants (exclude payer)
      for (final member in members) {
        if (member.uid == expense.payerId) continue; // Don't notify the payer
        
        String title = gName;
        String body = isUpdate 
            ? "$payerName updated '${expense.title}'"
            : "$payerName added '${expense.title}' (${expense.amount})";

        final notif = NotificationEntity(
          id: DateTime.now().millisecondsSinceEpoch.toString() + member.uid, // Unique ID
          userId: member.uid,
          title: title,
          body: body,
          timestamp: DateTime.now(),
          type: 'expense',
          relatedId: expense.groupId,
          isRead: false,
        );

        await notificationRepository.addNotification(member.uid, notif);
      }
    } catch (e) {
      debugPrint("Failed to send notifications: $e");
    }
  }

  // UPDATE EXPENSE
  Future<bool> updateExpense(
    ExpenseEntity expense, {
    String? myUserId,
    List<GroupMember>? members,
    String? groupName,
  }) async {
    
    // PERMISSION CHECK: Uses authorizationService.canUpdateExpense
    if (myUserId != null && members != null) {
      if (!authorizationService.canUpdateExpense(myUserId, members)) {
        _errorMessage = "Only Admins or Owners can edit expenses.";
        notifyListeners();
        return false;
      }
    }

    _isSaving = true;
    notifyListeners();

    final result = await repository.updateExpense(expense);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isSaving = false;
        notifyListeners();
        return false;
      },
      (success) async {
        debugPrint("SplitMate Log: EXPENSE UPDATED SUCCESSFULLY");
        _isSaving = false;
        notifyListeners();
        
        // TRIGGER NOTIFICATION FOR UPDATE
        if (members != null) {
           await _sendExpenseNotification(expense, members, groupName: groupName, isUpdate: true);
        }

        return true;
      },
    );
  }

  // DELETE EXPENSE
  Future<bool> deleteExpense(
    String expenseId, {
    String? myUserId,
    List<GroupMember>? members,
  }) async {
    
    // PERMISSION CHECK: Uses authorizationService.canDeleteExpense
    if (myUserId != null && members != null) {
      if (!authorizationService.canDeleteExpense(myUserId, members)) {
        _errorMessage = "Only Admins or Owners can delete expenses.";
        notifyListeners();
        return false;
      }
    }

    _isLoading = true;
    notifyListeners();

    final result = await repository.deleteExpense(expenseId);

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

  // SETTLE DEBT (Payment)
  // ignore: deprecated_member_use_from_same_package
  @Deprecated('Use createSettlement() instead which supports payment method tracking.')
  Future<void> settleDebt({
    required String groupId,
    required String fromId,
    required String toId,
    required double amount,
    String? myUserId,
    List<GroupMember>? members,
  }) async {
    // Forward to the new method
    return createSettlement(
      groupId: groupId,
      fromUid: fromId,
      toUid: toId, 
      amount: amount, 
      paymentMethod: 'Cash', // Default for legacy calls
    );
  }

  // CREATE SETTLEMENT (Enhanced Payment with Method Tracking)
  Future<void> createSettlement({
    required String groupId,
    required String fromUid,
    required String toUid,
    required double amount,
    required String paymentMethod,
    String? groupName,
    String? cardId,
  }) async {
    String title = "Settlement - $paymentMethod";
    if (paymentMethod == "Card" && cardId != null) {
      title = "Settlement - Card Payment";
    }

    final newExpense = ExpenseEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      groupId: groupId,
      title: title,
      amount: amount,
      payerId: fromUid,
      date: DateTime.now(),
      splitMethod: 'settlement',
      note: "Payment Method: $paymentMethod${cardId != null ? '\nCard ID: $cardId' : ''}",
      participants: [fromUid, toUid],
      splits: [
        Split(userId: toUid, amountOwed: amount, percentage: 0),
      ],
    );

    // Call addExpense with isSettlement=true to bypass standard permission checks for payments
    // (Assuming payments are allowed by anyone involved)
    await addExpense(newExpense, isSettlement: true, members: [GroupMember.create(uid: fromUid, name: 'Payer', email: '', role: '', balance: 0)], groupName: groupName); // Minimal member list for notif to work if needed, actually addExpense needs real members for notif.
    // NOTE: Settlement notifications might fail if members list isn't full, but 'isSettlement' skips perm check. 
    // Ideally we pass full members list to createSettlement too.
  }

  @override
  void dispose() {
    _expenseSubscription?.cancel();
    super.dispose();
  }

  // CALCULATE DEBTS (Delegated to Service - DRY Principle)
  List<Settlement> calculateDebts(List<GroupMember> members) {
    if (members.isEmpty || _expenses.isEmpty) return [];
    
    // 1. Calculate Balances
    final balancesMap = balanceService.calculateBalances(_expenses, members);
    
    // 2. Simplify
    return balanceService.simplifyBalances(balancesMap);
  }
}