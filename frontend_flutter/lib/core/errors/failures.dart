/// Base failure classes for error handling
library;

abstract class Failure {
  const Failure([this.message]);
  final String? message;

  String get displayMessage => message ?? 'An error occurred';
}

// Server Failures
class ServerFailure extends Failure {
  const ServerFailure([super.message]);
  @override
  String get displayMessage => message ?? 'Server error occurred';
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message]);
  @override
  String get displayMessage => message ?? 'Network error. Please check your connection';
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message]);
  @override
  String get displayMessage => message ?? 'Unauthorized. Please login again';
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message]);
  @override
  String get displayMessage => message ?? 'Resource not found';
}

class ValidationFailure extends Failure {
  const ValidationFailure([super.message]);
  @override
  String get displayMessage => message ?? 'Validation error';
}

class CacheFailure extends Failure {
  const CacheFailure([super.message]);
  @override
  String get displayMessage => message ?? 'Cache error occurred';
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message]);
  @override
  String get displayMessage => message ?? 'An unexpected error occurred';
}
