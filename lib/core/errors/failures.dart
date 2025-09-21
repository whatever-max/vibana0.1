// lib/core/errors/failures.dart
import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final int? statusCode; // Add statusCode here, make it optional

  const Failure({required this.message, this.statusCode});

  @override
  List<Object?> get props => [message, statusCode];
}

// General server failure
class ServerFailure extends Failure {
  const ServerFailure({required String message, int? statusCode})
      : super(message: message, statusCode: statusCode);
}

// Cache failure
class CacheFailure extends Failure {
  const CacheFailure({required String message}) : super(message: message);
}

// Authentication specific failure
class AuthenticationFailure extends Failure {
  const AuthenticationFailure({required String message, int? statusCode})
      : super(message: message, statusCode: statusCode);
}

// General platform/unexpected failure
class GeneralFailure extends Failure {
  const GeneralFailure({required String message, int? statusCode})
      : super(message: message, statusCode: statusCode);
}

// Not Found Failure (can be a specialization of ServerFailure or its own type)
class NotFoundFailure extends ServerFailure {
  const NotFoundFailure({required String message})
      : super(message: message, statusCode: 404);
}

