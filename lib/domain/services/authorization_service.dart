import '../entities/group_entity.dart';

class AuthorizationService {
  /// Check if user is admin or owner
  bool isAdminOrOwner(String userId, List<GroupMember> members) {
    return members.any(
      (m) => m.uid == userId && 
          (m.role == GroupMember.roleAdmin || m.role == GroupMember.roleOwner),
    );
  }

  /// Check if user can add expense to group
  bool canAddExpense(String userId, List<GroupMember> members) {
    final member = members.firstWhere(
      (m) => m.uid == userId,
      orElse: () => throw Exception('User not found in group'),//handled in expense provider
    );
    return member.canAddExpense;
  }

  /// Check if user can delete expense (must be owner or admin)
  bool canDeleteExpense(String userId, List<GroupMember> members) {
    return isAdminOrOwner(userId, members);
  }

  /// Check if user can update expense (must be owner or admin)
  bool canUpdateExpense(String userId, List<GroupMember> members) {
    return isAdminOrOwner(userId, members);
  }

  /// Check if user can close group (must be owner only)
  bool canCloseGroup(String userId, List<GroupMember> members) {
    final member = members.firstWhere(
      (m) => m.uid == userId,
      orElse: () => throw Exception('User not found in group'),
    );
    return member.isOwner;
  }
}
