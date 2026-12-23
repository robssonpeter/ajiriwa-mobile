/// Exception thrown when a server error occurs
class ServerException implements Exception {
  /// Error message
  final String message;

  /// Constructor
  ServerException([this.message = 'Server error']);
}

/// Exception thrown when a cache error occurs
class CacheException implements Exception {
  /// Error message
  final String message;

  /// Constructor
  CacheException([this.message = 'Cache error']);
}

/// Exception thrown when a network error occurs
class NetworkException implements Exception {
  /// Error message
  final String message;

  /// Constructor
  NetworkException([this.message = 'Network error']);
}

/// Exception thrown when an authentication error occurs
class AuthException implements Exception {
  /// Error message
  final String message;

  /// Constructor
  AuthException([this.message = 'Authentication error']);
}

/// The server refused because the user's plan does not include this feature (HTTP 403 with an
/// upgrade hint). Screens answer it by offering a purchase instead of showing an error.
class FeatureLockedException extends AuthException {
  /// Constructor
  FeatureLockedException([super.message = "This isn't included in your current plan.", this.reason]);

  /// The server's reason code when it gives one (`rewrite_limit`: the free rewrites of a bought
  /// cover letter are used up, so it can be bought again)
  final String? reason;
}
