// lib/core/errors/exceptions.dart

class ServerException implements Exception {
  final String message;
  ServerException({this.message = 'A server error occurred.'});
}

class CacheException implements Exception {
  final String message;
  CacheException({this.message = 'A cache error occurred.'});
}

class AuthException implements Exception { // Specific for Supabase Auth errors
  final String message;
  AuthException({required this.message});
}

class NetworkException implements Exception {
  final String message;
  NetworkException({this.message = 'A network error occurred. Please check your connection.'});
}
