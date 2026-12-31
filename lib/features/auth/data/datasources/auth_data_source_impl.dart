import '../linkedin_sign_in.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:flutter/services.dart';
import '../../../../core/l10n/failure_text.dart';
import 'package:flutter/foundation.dart';
import '../google_sign_in_setup.dart';
import '../../../dashboard/data/dashboard_cache.dart';
import '../../../jobs/data/jobs_cache.dart';
import 'dart:convert';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/network/api_client.dart';
import '../models/user_model.dart';
import 'auth_data_source.dart';

/// Implementation of the AuthDataSource interface
class AuthDataSourceImpl implements AuthDataSource {
  /// API client
  final ApiClient apiClient;

  /// User data key for secure storage
  static const String userDataKey = 'user_data';

  /// Constructor
  AuthDataSourceImpl({
    required this.apiClient,
  });

  @override
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await apiClient.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
        headers: {
          'Accept': 'application/json',
        },
      );

      return await _finishSignIn(response);
    } catch (e) {
      if (e is AuthException || e is ServerException) {
        throw e;
      } else {
        throw ServerException('Login failed');
      }
    }
  }

  @override
  Future<UserModel> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      final response = await apiClient.post(
        '/auth/register',
        data: {
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
          'password_confirmation': password,
        },
        headers: {
          'Accept': 'application/json',
        },
      );

      return await _finishSignIn(response);
    } catch (e) {
      if (e is AuthException || e is ServerException) {
        throw e;
      } else {
        throw ServerException('Registration failed');
      }
    }
  }

  @override
  Future<UserModel> loginWithGoogle() async {
    try {
      // 7.x will not sign anyone in before it has been initialised with the server client id
      await GoogleSignInSetup.ensureInitialized();
      // Sign out first to force the account picker every time
      await GoogleSignIn.instance.signOut();
      final account = await GoogleSignIn.instance.authenticate();

      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw AuthException('Failed to obtain Google ID token');
      }

      if (kDebugMode) {
        // Debug builds only: which client the token was issued for (never the token itself).
        try {
          final payload = json.decode(utf8.decode(
              base64Url.decode(base64Url.normalize(idToken.split('.')[1]))));
          debugPrint(
              'Google ID token: aud=${payload['aud']} azp=${payload['azp']} iss=${payload['iss']} email_verified=${payload['email_verified']}');
        } catch (_) {}
      }

      return _socialLogin(
        provider: 'google',
        idToken: idToken,
        name: account.displayName,
      );
    } on AuthException {
      rethrow;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw AuthException(FailureText.localize('Social sign-in cancelled'));
      }
      throw AuthException('Google sign-in failed: ${e.description}');
    } catch (e) {
      throw AuthException('Google sign-in failed: $e');
    }
  }

  @override
  Future<UserModel> loginWithApple() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final identityToken = credential.identityToken;
      if (identityToken == null) {
        throw AuthException('Failed to obtain Apple identity token');
      }

      // Construct display name — Apple only sends it on the very first sign-in
      final givenName = credential.givenName ?? '';
      final familyName = credential.familyName ?? '';
      final name = '${givenName} ${familyName}'.trim().isNotEmpty
          ? '${givenName} ${familyName}'.trim()
          : null;

      return _socialLogin(
        provider: 'apple',
        idToken: identityToken,
        name: name,
      );
    } on AuthException {
      rethrow;
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        throw AuthException(FailureText.localize('Social sign-in cancelled'));
      }
      throw AuthException('Apple sign-in failed: ${e.message}');
    } catch (e) {
      throw AuthException('Apple sign-in failed: $e');
    }
  }

  @override
  Future<UserModel> loginWithLinkedIn() async {
    final verifier = LinkedInSignIn.newVerifier();

    final String callback;
    try {
      callback = await FlutterWebAuth2.authenticate(
        url: LinkedInSignIn.startUri(verifier).toString(),
        callbackUrlScheme: LinkedInSignIn.callbackScheme,
      );
    } on PlatformException catch (e) {
      // Closing the browser sheet is not an error worth shouting about
      if (e.code == 'CANCELED') {
        throw AuthException(FailureText.localize('Social sign-in cancelled'));
      }
      throw AuthException(FailureText.localize('Social sign-in failed'));
    }

    final result = LinkedInSignIn.parseCallback(Uri.parse(callback));
    if (!result.ok) {
      throw AuthException(FailureText.localize(
          result.failure == LinkedInFailure.cancelled ? 'Social sign-in cancelled' : 'Social sign-in failed'));
    }

    final dynamic response;
    try {
      response = await apiClient.post(
        '/auth/social/exchange',
        data: {'code': result.code, 'verifier': verifier},
        headers: {'Accept': 'application/json'},
      );
    } on AuthException {
      throw AuthException(FailureText.localize('Social sign-in failed'));
    }
    return _finishSignIn(response);
  }

  /// Shared logic: send the provider ID token to the backend and
  /// return a fully authenticated [UserModel] with a Sanctum token.
  Future<UserModel> _socialLogin({
    required String provider,
    required String idToken,
    String? name,
  }) async {
    final dynamic response;
    try {
      response = await apiClient.post(
        '/auth/social',
        data: {
          'provider': provider,
          'id_token': idToken,
          if (name != null) 'name': name,
        },
        headers: {'Accept': 'application/json'},
      );
    } on AuthException {
      // The server turned the token down (401) or the account may not sign in here (403): say so in
      // words, not "Unauthorized".
      throw AuthException(FailureText.localize('Social sign-in failed'));
    }

    return _finishSignIn(response);
  }

  /// The login response of the server (user + token) saved as the signed-in user.
  ///
  /// A new session: the profile chosen in the previous one is forgotten (it was sent with the next
  /// account's requests, whose dashboard then failed with "profile not found"), and the full
  /// account is loaded from /profile: the login reply has no profiles or profile names, so the
  /// switcher disappeared and the greeting showed the account name.
  Future<UserModel> _finishSignIn(dynamic response) async {
    final userData = response['user'] as Map<String, dynamic>;
    final userMap = {
      ...userData,
      'token': response['token'],
      'message': response['message'],
    };

    await apiClient.secureStorage.delete(key: ApiClient.candidateIdKey);
    await apiClient.saveToken(response['token']);
    await apiClient.secureStorage.write(
      key: userDataKey,
      value: json.encode(userMap),
    );

    // A brand-new account may have no profile yet (404): then the login reply is all there is.
    return await getCurrentUser() ?? UserModel.fromJson(userMap);
  }

  @override
  Future<void> logout() async {
    try {
      await apiClient.post('/auth/logout');
      await apiClient.deleteToken();

      // Delete stored user data, and the chosen profile (it belongs to this account only)
      await apiClient.secureStorage.delete(key: userDataKey);
      await apiClient.secureStorage.delete(key: ApiClient.candidateIdKey);
      await JobsCache.clear();
      await DashboardCache.clear();
    } catch (e) {
      throw ServerException('Logout failed');
    }
  }

  @override
  Future<void> deleteAccount({String? password}) async {
    // The server checks the password (email accounts) or the typed DELETE (Google, Apple, LinkedIn).
    await apiClient.post('/auth/delete-account', data: {
      'confirm': 'DELETE',
      if (password != null && password.isNotEmpty) 'password': password,
    });
    // The token is gone with the account: clear the phone without calling logout (it would fail).
    await apiClient.deleteToken();
    await apiClient.secureStorage.delete(key: userDataKey);
    await apiClient.secureStorage.delete(key: ApiClient.candidateIdKey);
    await JobsCache.clear();
    await DashboardCache.clear();
  }

  @override
  Future<UserModel?> checkAuth() async {
    try {
      final token = await apiClient.getToken();
      if (token == null) {
        return null;
      }

      // Check for stored candidate ID
      final storedCandidateIdStr =
          await apiClient.secureStorage.read(key: ApiClient.candidateIdKey);
      final int? storedCandidateId = storedCandidateIdStr != null
          ? int.tryParse(storedCandidateIdStr)
          : null;

      try {
        // Try to get current user from server
        final user = await getCurrentUser(candidateId: storedCandidateId);
        if (user != null || storedCandidateId == null) return user;
        // The stored profile isn't this account's (left by another account before sign-out was
        // fixed): forget it and take the account's default profile.
        await apiClient.secureStorage.delete(key: ApiClient.candidateIdKey);
        final fallback = await getCurrentUser();
        if (fallback == null) {
          // Both failed: offline or the server is down, not a foreign profile. Keep the choice.
          await apiClient.secureStorage.write(key: ApiClient.candidateIdKey, value: storedCandidateIdStr);
        }
        return fallback;
      } catch (e) {
        // If server request fails, try to get user from local storage
        final userDataString =
            await apiClient.secureStorage.read(key: userDataKey);
        if (userDataString != null) {
          try {
            final userMap = json.decode(userDataString) as Map<String, dynamic>;
            return UserModel.fromJson(userMap);
          } catch (e) {
            // If parsing fails, return null
            return null;
          }
        }
        return null;
      }
    } catch (e) {
      // Try to get user from local storage as a fallback
      try {
        final userDataString =
            await apiClient.secureStorage.read(key: userDataKey);
        if (userDataString != null) {
          final userMap = json.decode(userDataString) as Map<String, dynamic>;
          return UserModel.fromJson(userMap);
        }
      } catch (_) {
        // Ignore errors when reading from storage
      }
      return null;
    }
  }

  @override
  Future<UserModel?> getCurrentUser({int? candidateId}) async {
    try {
      // As a query parameter, not in the path: the client adds the stored candidate_id when the
      // parameters lack one, so '/profile?candidate_id=NEW' went out with the old id appended too
      // and the server answered with the old profile (the switch "didn't take").
      final response = await apiClient.get(
        '/profile',
        queryParameters: candidateId != null ? {'candidate_id': candidateId} : null,
      );

      // Save user data for offline access
      await apiClient.secureStorage.write(
        key: userDataKey,
        value: json.encode(response),
      );

      final user = UserModel.fromJson(response);
      // Remember the profile the server answered with (asked for, or its default after sign-in),
      // so every later request names the same one.
      final selected = candidateId ?? user.selectedCandidateId;
      if (selected != null) {
        await apiClient.secureStorage.write(
          key: ApiClient.candidateIdKey,
          value: selected.toString(),
        );
      }

      return user;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<UserModel> switchProfile(int candidateId) async {
    try {
      final user = await getCurrentUser(candidateId: candidateId);
      if (user == null) {
        throw ServerException('Failed to switch profile');
      }
      return user;
    } catch (e) {
      if (e is ServerException) throw e;
      throw ServerException('An error occurred while switching profile');
    }
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    try {
      await apiClient.post(
        '/auth/forgot-password',
        data: {
          'email': email,
        },
        headers: {
          'Accept': 'application/json',
        },
      );
    } catch (e) {
      if (e is ServerException) {
        throw e;
      } else {
        throw ServerException('Password reset request failed');
      }
    }
  }

  @override
  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      await apiClient.put(
        '/profile/password',
        data: {
          'current_password': oldPassword,
          'password': newPassword,
          'password_confirmation': newPassword,
        },
      );
    } catch (e) {
      if (e is ServerException) {
        throw e;
      } else {
        throw ServerException('Password change failed');
      }
    }
  }
}
