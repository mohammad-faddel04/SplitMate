import 'dart:io';
import 'dart:typed_data';
import 'package:fpdart/fpdart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../domain/interfaces/group_repository.dart';
import '../../domain/entities/group_entity.dart';
import '../../domain/failures/failures.dart';
import '../models/group_model.dart';
import '../../domain/entities/user_entity.dart';
class GroupRepositoryImpl implements GroupRepository {
  final FirebaseFirestore _firestore;

  GroupRepositoryImpl(this._firestore);
@override
Future<Either<Failure, void>> createGroup(GroupEntity group) async {
  try {
    // ✅ The Model now automatically adds 'memberIds' inside toMap()
    final groupModel = GroupModel.fromEntity(group);
    
    await _firestore.collection('groups').add(groupModel.toMap());
    
    return const Right(null);
  } catch (e) {
    return Left(ServerFailure(e.toString()));
  }
}

  // --- CHANGED: REAL-TIME IMPLEMENTATION ---
  @override
  Stream<List<GroupEntity>> getUserGroups(String userId) {
    return _firestore
        .collection('groups')
        .where('memberIds', arrayContains: userId)
        .snapshots() // <--- Listen for changes
        .map((snapshot) {
          return snapshot.docs
              .map<GroupEntity>((doc) => GroupModel.fromMap(doc.data(), doc.id))
              .toList();
        });
  }

  // --- Rest of the methods remain Futures (One-time actions) ---

  @override
  Future<Either<Failure, void>> joinGroup({required String inviteCode, required String userId}) async {
    try {
      final querySnapshot = await _firestore
          .collection('groups')
          .where('inviteCode', isEqualTo: inviteCode)
          .get();

      if (querySnapshot.docs.isEmpty) return const Left(ServerFailure("Invalid invite code"));

      final groupDoc = querySnapshot.docs.first;
      final groupData = groupDoc.data();
      final groupId = groupDoc.id;

      final List<dynamic> memberIds = groupData['memberIds'] ?? [];
      if (memberIds.contains(userId)) return const Left(ServerFailure("You are already in this group"));

      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return const Left(ServerFailure("User profile not found"));
      
      final userData = userDoc.data()!;
      
      final newMember = GroupMemberModel.create(
        uid: userId,
        email: userData['email'] ?? '',
        name: userData['name'] ?? 'Unknown',
        profilePictureUrl: userData['profilePictureUrl'],
        balance: 0.0,
        role: GroupMember.roleMember, 
      );

      await _firestore.collection('groups').doc(groupId).update({
        'members': FieldValue.arrayUnion([newMember.toMap()]),
        'memberIds': FieldValue.arrayUnion([userId]),
      });

      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
  
  @override
  Future<Either<Failure, void>> leaveGroup({required String groupId, required String userId}) async {
    try {
      final groupDoc = await _firestore.collection('groups').doc(groupId).get();
      if (!groupDoc.exists) return const Left(ServerFailure("Group not found"));

      final group = GroupModel.fromMap(groupDoc.data()!, groupDoc.id);

      final member = group.members.firstWhere((m) => m.uid == userId, orElse: () => throw Exception("Member not found"));

      if (member.balance != 0) {
        return const Left(ServerFailure("You must settle all balances before leaving."));
      }

      final updatedMembers = group.members
          .where((m) => m.uid != userId)
          .map((m) => GroupMemberModel.fromEntity(m).toMap())
          .toList();

      await _firestore.collection('groups').doc(groupId).update({
        'members': updatedMembers,
        'memberIds': FieldValue.arrayRemove([userId]),
      });

      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, GroupEntity>> getGroupDetails(String groupId) async {
    try {
      final doc = await _firestore.collection('groups').doc(groupId).get();
      if(doc.exists) {
        return Right(GroupModel.fromMap(doc.data()!, doc.id));
      } else {
        return const Left(ServerFailure("Group not found"));
      }
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

   @override
  Future<Either<Failure, void>> closeGroup(String groupId, String userId) async {
    try {
      final doc = await _firestore.collection('groups').doc(groupId).get();
      if (!doc.exists) return const Left(ServerFailure("Group not found"));

      final group = GroupModel.fromMap(doc.data()!, doc.id);

      final isOwner = group.members.any((m) => m.uid == userId && m.role == GroupMember.roleOwner);

      if (!isOwner) {
        return const Left(InsufficientPermissionsFailure("Only the owner can close this group"));
      }

      await _firestore.collection('groups').doc(groupId).update({'isActive': false});
      
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
 // Inside GroupRepositoryImpl class

  @override
  Future<Either<Failure, void>> updateGroup(GroupEntity group) async {
    try {
      // ✅ SAFETY FIX: Bypassing GroupModel entirely to avoid casting errors (GroupEntity !is GroupModel)
      // We manually construct the Map to send to Firestore.
      
      final membersMap = group.members.map((m) {
        return {
          'uid': m.uid,
          'email': m.email,
          'name': m.name,
          'profilePictureUrl': m.profilePictureUrl,
          'balance': m.balance,
          'role': m.role,
        };
      }).toList();

      final groupMap = {
        'name': group.name,
        'description': group.description,
        'currency': group.currency,
        'image': group.image,
        'inviteCode': group.inviteCode,
        'createdWait': Timestamp.fromDate(group.createdAt),
        'members': membersMap,
        'memberIds': group.members.map((e) => e.uid).toList(),
      };

      await _firestore
          .collection('groups')
          .doc(group.id)
          .update(groupMap);
          
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
  @override
  Future<Either<Failure, UserEntity>> getUserByEmail(String email) async {
    try {
      // ✅ NEW: Searching for user document where email matches
      final query = await _firestore
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        // ✅ NEW: Fixed positional parameter (removed 'message:')
        return Left(ServerFailure("User not found"));
      }

      final data = query.docs.first.data();
      return Right(UserEntity(
        uid: query.docs.first.id,
        name: data['name'] ?? '',
        email: data['email'] ?? '',
      ));
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  // -------------------------------------------------------------
  // ✅ FIX 2: Add Member to Group Array
  // -------------------------------------------------------------
  @override
  Future<Either<Failure, bool>> addMemberToGroup({
    required String groupId,
    required GroupMember member,
  }) async {
    try {
      // ✅ NEW: Logic to transform Entity to Map for Firestore
      final memberMap = {
        'uid': member.uid,
        'name': member.name,
        'email': member.email,
        'role': member.role,
        'balance': member.balance,
      };

      

      // ✅ NEW: Updating both 'members' list and 'memberIds' list for real-time sync
      await _firestore.collection('groups').doc(groupId).update({
        'members': FieldValue.arrayUnion([memberMap]),
        'memberIds': FieldValue.arrayUnion([member.uid]),
      });

      return const Right(true);
    } catch (e) {
      // ✅ NEW: Ensuring every path returns a Failure to prevent null-return errors
      return Left(ServerFailure("Failed to add member: ${e.toString()}"));
    }
  }

  // ---------------------------------------------------------------------------
  // ✅ NEW: Image Upload Implementation
  // ---------------------------------------------------------------------------

  @override
  Future<Either<Failure, String>> uploadGroupImage(dynamic imageFile, String groupId) async {
    try {
      final ref = FirebaseStorage.instance
          .ref()
          .child('group_images')
          .child(groupId)
          .child('group_icon.jpg');

      await ref.putFile(imageFile as File);
      final url = await ref.getDownloadURL();
      return Right(url);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> uploadGroupImageWeb(Uint8List bytes, String groupId) async {
    try {
      final ref = FirebaseStorage.instance
          .ref()
          .child('group_images')
          .child(groupId)
          .child('group_icon_${DateTime.now().millisecondsSinceEpoch}.jpg');

      await ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      
      final url = await ref.getDownloadURL();
      return Right(url);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
