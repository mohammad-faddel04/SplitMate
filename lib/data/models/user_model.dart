import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    required super.email,
    required super.name,
    super.profilePictureUrl,
    super.phoneNumber,
    super.pushToken,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      profilePictureUrl: map['profilePictureUrl'],
      phoneNumber: map['phoneNumber'],
      pushToken: map['pushToken'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'profilePictureUrl': profilePictureUrl,
      'phoneNumber': phoneNumber,
      'pushToken': pushToken,
    };
  }

  // Convert Entity -> Model for Repository updates 
  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      uid: entity.uid,
      email: entity.email,
      name: entity.name,
      profilePictureUrl: entity.profilePictureUrl,
      phoneNumber: entity.phoneNumber,
      pushToken: entity.pushToken,
    );
  }
}