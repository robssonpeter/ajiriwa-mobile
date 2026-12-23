import '../l10n/failure_text.dart';
import 'package:equatable/equatable.dart';

/// Base class for all failures in the application
abstract class Failure extends Equatable {
  /// Constructor
  const Failure([this.properties = const <dynamic>[]]);

  /// Properties to be used in equality comparison
  final List<dynamic> properties;

  /// Error message
  String get message => toString();

  @override
  List<dynamic> get props => properties;
}

/// Server failure
class ServerFailure extends Failure {
  /// Error message
  final String? _message;

  /// Constructor
  const ServerFailure([this._message]) : super(const []);

  @override
  String get message => FailureText.localize(_message ?? 'Server error');

  @override
  List<dynamic> get props => [_message];

  @override
  String toString() => FailureText.localize(_message ?? 'Server error');
}

/// Cache failure
class CacheFailure extends Failure {
  /// Error message
  final String? _message;

  /// Constructor
  const CacheFailure([this._message]) : super(const []);

  @override
  String get message => FailureText.localize(_message ?? 'Cache error');

  @override
  List<dynamic> get props => [_message];

  @override
  String toString() => FailureText.localize(_message ?? 'Cache error');
}

/// Network failure
class NetworkFailure extends Failure {
  /// Error message
  final String? _message;

  /// Constructor
  const NetworkFailure([this._message]) : super(const []);

  @override
  String get message => FailureText.localize(_message ?? 'Network error');

  @override
  List<dynamic> get props => [_message];

  @override
  String toString() => FailureText.localize(_message ?? 'Network error');
}

/// Authentication failure
class AuthFailure extends Failure {
  /// Error message
  final String? _message;

  /// Constructor
  const AuthFailure([this._message]) : super(const []);

  @override
  String get message => FailureText.localize(_message ?? 'Authentication error');

  @override
  List<dynamic> get props => [_message];

  @override
  String toString() => FailureText.localize(_message ?? 'Authentication error');
}

/// The user's plan does not include the feature they asked for.
class FeatureLockedFailure extends Failure {
  final String _message;

  /// The server's reason code, if any (see FeatureLockedException.reason)
  final String? reason;

  /// Constructor
  const FeatureLockedFailure([this._message = "This isn't included in your current plan.", this.reason]) : super(const []);

  /// The free rewrites of a bought cover letter are used up: it can be bought again
  bool get rewritesUsedUp => reason == 'rewrite_limit';

  @override
  String get message => FailureText.localize(_message);

  @override
  List<dynamic> get props => [_message, reason];

  @override
  String toString() => _message;
}
