import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error_mapper.dart';
import '../../data/repositories/auth_repository.dart';
import 'auth_state.dart';

/// Manages login, registration, session restoration, profile updates, and logout.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthState());

  final AuthRepository _repository;

  /// Checks `SharedPreferences` to restore any active session.
  void restoreSession() {
    if (_repository.isLoggedIn) {
      final saved = _repository.getSavedUser();
      if (saved != null) {
        emit(state.copyWith(
          status: AuthStatus.authenticated,
          user: saved,
          clearError: true,
        ));
        return;
      }
    }
    emit(state.copyWith(
      status: AuthStatus.unauthenticated,
      clearUser: true,
      clearError: true,
    ));
  }

  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      final user = await _repository.login(
        identifier: identifier,
        password: password,
      );
      emit(state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
        clearError: true,
      ));
      return true;
    } catch (error) {
      emit(state.copyWith(
        status: AuthStatus.failure,
        errorMessage: ErrorMapper.map(error).message,
      ));
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    String? photoPath,
  }) async {
    emit(state.copyWith(status: AuthStatus.loading, clearError: true));
    try {
      final user = await _repository.register(
        fullName: fullName,
        email: email,
        password: password,
        photoPath: photoPath,
      );
      emit(state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
        clearError: true,
      ));
      return true;
    } catch (error) {
      emit(state.copyWith(
        status: AuthStatus.failure,
        errorMessage: ErrorMapper.map(error).message,
      ));
      return false;
    }
  }

  Future<void> updateProfilePhoto(String photoPath) async {
    final current = state.user;
    if (current == null) return;
    try {
      final updated = await _repository.updateProfilePhoto(current, photoPath);
      emit(state.copyWith(user: updated));
    } catch (_) {
      // Non-fatal; keep existing profile state.
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  void clearError() {
    if (state.errorMessage != null) {
      emit(state.copyWith(clearError: true));
    }
  }
}
