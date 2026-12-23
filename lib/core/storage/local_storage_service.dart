import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../constants/storage_keys.dart';

/// Typed wrapper around [SharedPreferences] for app persistence.
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<LocalStorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs);
  }

  // Onboarding
  bool get hasSeenOnboarding =>
      _prefs.getBool(StorageKeys.hasSeenOnboarding) ?? false;

  Future<void> setHasSeenOnboarding(bool value) async {
    await _prefs.setBool(StorageKeys.hasSeenOnboarding, value);
  }

  // Auth session
  bool get isLoggedIn => _prefs.getBool(StorageKeys.isLoggedIn) ?? false;

  Future<void> setIsLoggedIn(bool value) async {
    await _prefs.setBool(StorageKeys.isLoggedIn, value);
  }

  String? get authToken => _prefs.getString(StorageKeys.authToken);

  Future<void> setAuthToken(String? token) async {
    if (token == null || token.isEmpty) {
      await _prefs.remove(StorageKeys.authToken);
    } else {
      await _prefs.setString(StorageKeys.authToken, token);
    }
  }

  // Current user profile JSON
  Map<String, dynamic>? getCurrentUserJson() {
    final raw = _prefs.getString(StorageKeys.currentUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveCurrentUserJson(Map<String, dynamic> userJson) async {
    await _prefs.setString(StorageKeys.currentUser, jsonEncode(userJson));
  }

  // Locally registered users list
  List<Map<String, dynamic>> getRegisteredUsersJson() {
    final raw = _prefs.getString(StorageKeys.registeredUsers);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  Future<void> saveRegisteredUsersJson(
    List<Map<String, dynamic>> users,
  ) async {
    await _prefs.setString(StorageKeys.registeredUsers, jsonEncode(users));
  }

  /// Clears active session state while keeping `hasSeenOnboarding` and registered users.
  Future<void> clearSession() async {
    await _prefs.setBool(StorageKeys.isLoggedIn, false);
    await _prefs.remove(StorageKeys.authToken);
    await _prefs.remove(StorageKeys.currentUser);
  }

  // Theme preference: 'light' | 'dark' | 'system'
  String get themeMode => _prefs.getString(StorageKeys.themeMode) ?? 'light';

  Future<void> setThemeMode(String mode) async {
    await _prefs.setString(StorageKeys.themeMode, mode);
  }
}
