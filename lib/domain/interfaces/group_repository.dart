import 'dart:typed_data';
import 'package:fpdart/fpdart.dart';
import '../entities/group_entity.dart';
import '../failures/failures.dart';
import '../entities/user_entity.dart';

abstract class GroupRepository {
  //create group
  Future<Either<Failure, void>> createGroup(GroupEntity group);
  //return group member
  Stream<List<GroupEntity>> getUserGroups(String userId);
  //join group by invite code
  Future<Either<Failure, void>> joinGroup({required String inviteCode, required String userId});
  //leave group (check for balances before leaving)
  Future<Either<Failure, void>> leaveGroup({required String groupId, required String userId});
  //fetch group details
  Future<Either<Failure, GroupEntity>> getGroupDetails(String groupId);
  //close group by admin/owner
  Future<Either<Failure, void>> closeGroup(String groupId, String userId);
  //update group details
  Future<Either<Failure, void>> updateGroup(GroupEntity group);
  
  //Added for the Invite System -using email return ID
  Future<Either<Failure, UserEntity>> getUserByEmail(String email);
  //add member to group by email
  Future<Either<Failure, bool>> addMemberToGroup({
    required String groupId,
    required GroupMember member,
  }); 
  Future<Either<Failure, String>> uploadGroupImage(dynamic imageFile, String groupId);
  Future<Either<Failure, String>> uploadGroupImageWeb(Uint8List bytes, String groupId);
}