import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:collection/collection.dart';

import '../entities/group_entity.dart';
import '../interfaces/group_repository.dart';
import '../entities/expense_entity.dart';
import '../services/balance_simplification_service.dart';

class GroupProvider extends ChangeNotifier {
  final GroupRepository repository;
  final BalanceSimplificationService balanceService;
  StreamSubscription? _groupsSubscription;

  // State
  List<GroupEntity> _groups = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Constructor
  GroupProvider({
    required this.repository,
    required this.balanceService,
  });

  // Getters
  List<GroupEntity> get groups => _groups;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ---------------------------------------------------------------------------
  // 1. REAL-TIME DATA (Streams)
  // ---------------------------------------------------------------------------

  void listenToGroups(String userId) {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _groupsSubscription?.cancel();

    _groupsSubscription = repository.getUserGroups(userId).listen(
      (groupsList) {
        //Ensure strict List<GroupEntity> type to prevent casting errors
        _groups = List<GroupEntity>.from(groupsList);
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

  // ---------------------------------------------------------------------------
  // 2. CORE ACTIONS (Create / Join)
  // ---------------------------------------------------------------------------

  Future<bool> createGroup(GroupEntity group) async {
    _isLoading = true;
    notifyListeners();

    final result = await repository.createGroup(group);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (success) {
        debugPrint("SplitMate Log: GROUP CREATED SUCCESSFULLY");
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> joinGroup(String inviteCode, String userId) async {
    _isLoading = true;
    notifyListeners();

    final result = await repository.joinGroup(inviteCode: inviteCode, userId: userId);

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

  // ---------------------------------------------------------------------------
  // 3. SETTINGS ACTIONS (Update / Leave / Delete)
  // ---------------------------------------------------------------------------

  Future<String?> uploadGroupImage(File file, String groupId) async {
    _isLoading = true;
    notifyListeners();

    final result = await repository.uploadGroupImage(file, groupId);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return null;
      },
      (url) {
        _isLoading = false;
        notifyListeners();
        return url;
      },
    );
  }

  Future<String?> uploadGroupImageWeb(Uint8List bytes, String groupId) async {
    _isLoading = true;
    notifyListeners();

    final result = await repository.uploadGroupImageWeb(bytes, groupId);

    return result.fold(
      (failure) {
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return null;
      },
      (url) {
        _isLoading = false;
        notifyListeners();
        return url;
      },
    );
  }

  Future<bool> updateGroup(GroupEntity updatedGroup) async {
    _isLoading = true;
    notifyListeners();

    final index = _groups.indexWhere((g) => g.id == updatedGroup.id);
    List<GroupEntity>? previousGroups;
    if (index != -1) {
      previousGroups = List.from(_groups);
      _groups[index] = updatedGroup;
      notifyListeners();
    }

    final result = await repository.updateGroup(updatedGroup);
    
    return result.fold(
      (failure) {
        if (previousGroups != null) _groups = previousGroups;
        _errorMessage = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (_) {//we use " - " this because it is a void function and we don't need to do anything if it is successful
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> leaveGroup(String groupId, String userId) async {
    _isLoading = true;
    notifyListeners();

    final result = await repository.leaveGroup(groupId: groupId, userId: userId);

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

  Future<bool> deleteGroup(String groupId, String userId) async {
    _isLoading = true;
    notifyListeners();

    final result = await repository.closeGroup(groupId, userId);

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

  // ---------------------------------------------------------------------------
  // 4. INVITE MEMBER
  // ---------------------------------------------------------------------------

  Future<bool> inviteMemberByEmail(String groupId, String email) async {
    _isLoading = true;
    notifyListeners();

    final userResult = await repository.getUserByEmail(email);

    return userResult.fold(
      (failure) {
        _errorMessage = "User not found";
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (userEntity) async {
        final addResult = await repository.addMemberToGroup(
          groupId: groupId,
          member: GroupMember.create(
            uid: userEntity.uid,
            name: userEntity.name,
            email: userEntity.email,
            role: GroupMember.roleMember,
            balance: 0,
          ),
        );

        return addResult.fold(
          (fail) {
            _errorMessage = fail.message;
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
      },
    );
  }

  // ---------------------------------------------------------------------------
  // 5. SAFETY CHECKS (Leave Group Safe)
  // ---------------------------------------------------------------------------

  // Uses BalanceSimplificationService logic
  Future<String?> leaveGroupSafe({
    required String groupId,
    required String userId,
    required List<ExpenseEntity> currentExpenses, 
  }) async {
    _isLoading = true;
    notifyListeners();

    // 1. Get Group Members (Needed for calculation)
    final group = _groups.firstWhereOrNull((g) => g.id == groupId);
    if (group == null) {
      _isLoading = false;
      notifyListeners();
      return "Group not found locally.";
    }

    // 2. Calculate Balances
    final balancesMap = balanceService.calculateBalances(
      currentExpenses,
      group.members,
    );

    // 3. Check MY specific balance
    final myBalance = balancesMap[userId] ?? 0.0;

    // 4. Validate (Must be near 0)
    if (myBalance.abs() > 0.05) {
      _isLoading = false;
      notifyListeners();
      
      String status = myBalance > 0 ? "You are owed" : "You owe";
      debugPrint("SplitMate Log: LEAVE GROUP BLOCKED - UNSETTLED DEBT");
      return "Cannot leave! $status ${myBalance.abs().toStringAsFixed(2)} JOD.";
    }

    // 5. Safe to leave -> Call Repository
    final result = await repository.leaveGroup(groupId: groupId, userId: userId);

    return result.fold(
      (failure) {
        _isLoading = false;
        notifyListeners();
        return failure.message;
      },
      (success) {
        _isLoading = false;
        notifyListeners();
        return null; // Null means success
      },
    );
  }

  // ---------------------------------------------------------------------------
  // 6. UI HELPERS
  // ---------------------------------------------------------------------------

  double calculateTotalUserBalance(String userId) {
    return _groups.fold(0.0, (sum, group) {
      final member = group.members
          .where((m) => m.uid == userId)
          .firstOrNull; 
      return sum + (member?.balance ?? 0.0);
    });
  }

  @override
  void dispose() {
    _groupsSubscription?.cancel();
    super.dispose();
  }
}