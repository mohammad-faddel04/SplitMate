import 'package:equatable/equatable.dart';
import 'user_entity.dart';

class GroupEntity extends Equatable {
  final String id;
  final String name;
  final String description;
  final String currency;
  final String? image;
  final List<GroupMember> members;
  final DateTime createdAt;
  final String inviteCode;
  //copyWith helper
  GroupEntity copyWith({
    String? id,
    String? name,
    String? description,
    String? currency,
    String? image,
    DateTime? createdAt,
    List<GroupMember>? members,
  }) {
    return GroupEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      currency: currency ?? this.currency,
      image: image ?? this.image,
      createdAt: createdAt ?? this.createdAt,
      members: members ?? this.members,
    );
  }

  const GroupEntity({
    required this.id,
    required this.name,
    required this.description,
    this.currency = 'JOD',
    this.image,
    this.members = const [],
    required this.createdAt,
    this.inviteCode = '',
  });

  @override
  List<Object?> get props => [id, name, description, currency, image, members, createdAt, inviteCode];
}

// Sub-class for members inside a group
class GroupMember {
  final UserEntity user;
  final double balance; // Amount they owe or are owed
  final String role;    // 'admin', 'owner', or 'member'

  static const String roleOwner = 'owner';
  static const String roleAdmin = 'admin';
  static const String roleMember = 'member';

  // Convenience getters for user properties
  String get uid => user.uid;
  String get name => user.name;
  String get email => user.email;
  String? get profilePictureUrl => user.profilePictureUrl;
  String? get phoneNumber => user.phoneNumber;

  const GroupMember({
    required this.user,
    this.balance = 0.0,
    this.role = roleMember,
  });

  // Logic Helpers
  bool get isOwner => role == roleOwner;
  bool get isAdmin => role == roleAdmin;
  bool get canAddExpense => role == roleOwner || role == roleAdmin;
  bool get canCloseGroup => role == roleOwner;

  // Helper to create a GroupMember directly with user properties
  factory GroupMember.create({
    required String uid,
    required String name,
    required String email,
    String? profilePictureUrl,
    String? phoneNumber,
    double balance = 0.0,
    String role = roleMember,
  }) {
    return GroupMember(
      user: UserEntity(
        uid: uid,
        name: name,
        email: email,
        profilePictureUrl: profilePictureUrl,
        phoneNumber: phoneNumber,
      ),
      balance: balance,
      role: role,
    );
  }

  // Copy with
  GroupMember copyWith({
    UserEntity? user,
    double? balance,
    String? role,
  }) {
    return GroupMember(
      user: user ?? this.user,
      balance: balance ?? this.balance,
      role: role ?? this.role,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GroupMember &&
          runtimeType == other.runtimeType &&
          user == other.user &&
          balance == other.balance &&
          role == other.role;

  @override
  int get hashCode => user.hashCode ^ balance.hashCode ^ role.hashCode;
}