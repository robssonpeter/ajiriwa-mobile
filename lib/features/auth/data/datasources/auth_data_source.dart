import '../models/user_model.dart';

/// Data source interface for authentication
abstract class AuthDataSource {
  /// Login with email and password
  Future<UserModel> login({
    required String email,
    required String password,
  });

  /// Register a new user
  Future<UserModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  });

  /// Login with Google
  Future<UserModel> loginWithGoogle();

  /// Login with Apple
  Future<UserModel> loginWithApple();

  /// Login with LinkedIn (the website's LinkedIn login in the system browser, then a one-time code)
  Future<UserModel> loginWithLinkedIn();

  /// Logout the current user
  Future<void> logout();

  /// Check if the user is authenticated
  Future<UserModel?> checkAuth();

  /// Get the current user
  Future<UserModel?> getCurrentUser({int? candidateId});

  /// Switch to a different candidate profile
  Future<UserModel> switchProfile(int candidateId);

  /// Deletes the account on the server, then everything this phone kept for it.
  Future<void> deleteAccount({String? password});

  /// Request password reset for the given email
  Future<void> forgotPassword({
    required String email,
  });

  /// Change the authenticated user's password
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  });
}
