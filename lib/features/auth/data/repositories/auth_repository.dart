import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/storage/local_storage_service.dart';
import '../models/user_model.dart';

/// Handles authentication using both locally registered users (`SharedPreferences`)
/// and DummyJSON Auth API (`POST /auth/login`).
class AuthRepository {
  AuthRepository({
    required this._apiClient,
    required this._storage,
  });

  final ApiClient _apiClient;
  final LocalStorageService _storage;

  UserModel? getSavedUser() {
    final json = _storage.getCurrentUserJson();
    if (json == null) return null;
    return UserModel.fromJson(json);
  }

  bool get isLoggedIn => _storage.isLoggedIn && getSavedUser() != null;

  Future<UserModel> login({
    required String identifier,
    required String password,
  }) async {
    final normalized = identifier.trim().toLowerCase();

    // 1. Check locally registered users first so newly registered users always succeed.
    final registered = _storage
        .getRegisteredUsersJson()
        .map(UserModel.fromJson)
        .toList();

    final localMatch = registered.where((u) {
      final matchesEmail = u.email.trim().toLowerCase() == normalized;
      final matchesUsername = u.username?.trim().toLowerCase() == normalized;
      return matchesEmail || matchesUsername;
    }).firstOrNull;

    if (localMatch != null) {
      if (localMatch.password != password) {
        throw const AppException('Incorrect password. Please try again.');
      }
      final sessionUser = localMatch.copyWith(password: null);
      await _persistSession(sessionUser, token: 'local_token_${sessionUser.id}');
      return sessionUser;
    }

    // 2. Otherwise try DummyJSON Auth API (supports usernames such as `emilys` / `emilyspass`).
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        ApiConstants.login,
        data: {
          'username': identifier.trim(),
          'password': password,
          'expiresInMins': 60,
        },
      );
      final data = response.data;
      if (data == null) {
        throw const AppException('Unable to sign in. Empty response from server.');
      }
      final user = UserModel.fromDummyJson(data);
      final token = (data['accessToken'] ?? data['token'])?.toString();
      await _persistSession(user, token: token);
      return user;
    } on AppException catch (e) {
      if (e.isNetworkError) rethrow;
      throw const AppException(
        'Invalid credentials. Register a new account or try DummyJSON demo login (emilys / emilyspass).',
      );
    }
  }

  Future<UserModel> register({
    required String fullName,
    required String email,
    required String password,
    String? photoPath,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final registered = _storage
        .getRegisteredUsersJson()
        .map(UserModel.fromJson)
        .toList();

    final alreadyExists = registered.any(
      (u) => u.email.trim().toLowerCase() == normalizedEmail,
    );
    if (alreadyExists) {
      throw const AppException('An account with this email already exists.');
    }

    final newUser = UserModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      fullName: fullName.trim(),
      email: normalizedEmail,
      username: normalizedEmail.split('@').first,
      photoPath: photoPath,
      password: password,
    );

    registered.add(newUser);
    await _storage.saveRegisteredUsersJson(
      registered.map((u) => u.toJson(includePassword: true)).toList(),
    );

    final sessionUser = UserModel(
      id: newUser.id,
      fullName: newUser.fullName,
      email: newUser.email,
      username: newUser.username,
      photoPath: newUser.photoPath,
    );
    await _persistSession(sessionUser, token: 'local_token_${sessionUser.id}');
    return sessionUser;
  }

  Future<UserModel> updateProfilePhoto(UserModel currentUser, String photoPath) async {
    final updated = currentUser.copyWith(photoPath: photoPath);
    await _storage.saveCurrentUserJson(updated.toJson());

    // Keep local registered user record in sync if applicable.
    final registered = _storage.getRegisteredUsersJson();
    final index = registered.indexWhere((u) => u['id'] == currentUser.id);
    if (index != -1) {
      registered[index] = {
        ...registered[index],
        'photoPath': photoPath,
      };
      await _storage.saveRegisteredUsersJson(registered);
    }

    return updated;
  }

  Future<void> logout() async {
    await _storage.clearSession();
  }

  Future<void> _persistSession(UserModel user, {String? token}) async {
    await _storage.setIsLoggedIn(true);
    await _storage.setAuthToken(token);
    await _storage.saveCurrentUserJson(user.toJson());
  }
}
