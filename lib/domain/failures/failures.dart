import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

// General Server Failures (Firebase down, database error)
class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

// Network/Internet Failures
class ConnectionFailure extends Failure {
  const ConnectionFailure() : super('No Internet Connection');
}

// Auth Specific Failures
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

class InvalidInputFailure extends Failure {
  const InvalidInputFailure(super.message);
}

// Feature Specific Failures
class GroupNotFoundFailure extends Failure {
  const GroupNotFoundFailure() : super("Group not found or you don't have access.");
}

class InsufficientPermissionsFailure extends Failure {
  const InsufficientPermissionsFailure(super.message);
}
class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}
