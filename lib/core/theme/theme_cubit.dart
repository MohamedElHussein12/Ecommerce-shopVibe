import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../storage/local_storage_service.dart';

/// Persists and broadcasts the user's selected [ThemeMode].
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit(this._storage) : super(_loadThemeMode(_storage));

  final LocalStorageService _storage;

  static ThemeMode _loadThemeMode(LocalStorageService storage) {
    return switch (storage.themeMode) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }

  bool get isDarkMode => state == ThemeMode.dark;

  Future<void> toggleTheme() async {
    final nextMode = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(nextMode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    emit(mode);
    final key = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
    };
    await _storage.setThemeMode(key);
  }
}
