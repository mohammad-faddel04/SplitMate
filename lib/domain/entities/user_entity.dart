import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String uid;
  final String email;
  final String name;
  final String? profilePictureUrl;
  final String? phoneNumber;
  final String? pushToken;

  const UserEntity({
    required this.uid,
    required this.email,
    required this.name,
    this.profilePictureUrl,
    this.phoneNumber,
    this.pushToken,
  });

  @override
  List<Object?> get props => [
    uid, 
    email, 
    name, 
    profilePictureUrl, 
    phoneNumber, 
    pushToken
  ];

  UserEntity copyWith({
    String? uid,
    String? email,
    String? name,
    String? profilePictureUrl,
    String? phoneNumber,
    String? pushToken,
  }) {
    return UserEntity(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      pushToken: pushToken ?? this.pushToken,
    );
  }
}