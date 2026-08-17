import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/group_entity.dart';
import '../../domain/entities/user_entity.dart';

class GroupModel extends GroupEntity {
  const GroupModel({
    required super.id, 
    required super.name,
    required super.description, 
    super.currency,
    required super.inviteCode,
    super.image,
    required super.createdAt,
    required super.members,
  });

  // ✅ FIX: fromEntity for GroupModel must stay in the GroupModel class
  factory GroupModel.fromEntity(GroupEntity entity) {
    return GroupModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      currency: entity.currency,
      image: entity.image,
      inviteCode: entity.inviteCode,
      createdAt: entity.createdAt,
      members: entity.members.map((m) => GroupMemberModel.fromEntity(m)).toList(),
    );
  }

  factory GroupModel.fromMap(Map<String, dynamic> map, String id) {
    return GroupModel(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      currency: map['currency'] ?? 'JOD',
      image: map['image'], 
      inviteCode: map['inviteCode'] ?? '',
      createdAt: (map['createdWait'] != null) 
          ? (map['createdWait'] as Timestamp).toDate() 
          : DateTime.now(),
      members: (map['members'] as List<dynamic>? ?? [])
          .map((e) => GroupMemberModel.fromMap(e))
          .toList(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'currency': currency,
      'image': image,
      'inviteCode': inviteCode,
      'createdWait': Timestamp.fromDate(createdAt),
      'members': members.map((e) => (e as GroupMemberModel).toMap()).toList(),
      'memberIds': members.map((e) => e.uid).toList(),
    };
  }
}

class GroupMemberModel extends GroupMember {
  const GroupMemberModel({
    required super.user,
    super.balance,
    super.role,
  });

  // ✅ FIX: fromEntity for GroupMemberModel must return a GroupMemberModel
  factory GroupMemberModel.fromEntity(GroupMember entity) {
    return GroupMemberModel(
      user: entity.user,
      balance: entity.balance,
      role: entity.role,
    );
  }

  /// Factory to create GroupMemberModel directly from user properties
  factory GroupMemberModel.create({
    required String uid,
    required String email,
    required String name,
    String? profilePictureUrl,
    String? phoneNumber,
    double balance = 0.0,
    String role = GroupMember.roleMember,
  }) {
    return GroupMemberModel(
      user: UserEntity(
        uid: uid,
        email: email,
        name: name,
        profilePictureUrl: profilePictureUrl,
        phoneNumber: phoneNumber,
      ),
      balance: balance,
      role: role,
    );
  }

  factory GroupMemberModel.fromMap(Map<String, dynamic> map) {
    return GroupMemberModel(
      user: UserEntity(
        uid: map['uid'] ?? '',
        email: map['email'] ?? '',
        name: map['name'] ?? '',
        profilePictureUrl: map['profilePictureUrl'],
      ),
      balance: (map['balance'] ?? 0.0).toDouble(),
      role: map['role'] ?? GroupMember.roleMember,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'profilePictureUrl': profilePictureUrl,
      'balance': balance,
      'role': role,
    };
  }
}