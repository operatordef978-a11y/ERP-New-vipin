import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

final authServiceProvider = Provider((ref) => AuthService());

final authStateProvider =
    StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) {
      return AuthNotifier(ref.watch(authServiceProvider));
    });

class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final AuthService _authService;

  AuthNotifier(this._authService) : super(const AsyncValue.loading()) {
    checkAuth();
  }

  Future<void> checkAuth() async {
    state = const AsyncValue.loading();
    try {
      final user = await _authService.getCurrentUser();
      state = AsyncValue.data(user);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<AuthResult> login(
    String role,
    String credential,
    String password,
  ) async {
    final result = await _authService.login(role, credential, password);
    if (result.success) {
      state = AsyncValue.data(result.user);
    }
    return result;
  }

  Future<AuthResult> signup(UserModel user, String plainPassword) async {
    final result = await _authService.signup(user, plainPassword);
    if (result.success) {
      state = AsyncValue.data(result.user);
    }
    return result;
  }

  Future<void> logout() async {
    await _authService.logout();
    state = const AsyncValue.data(null);
  }

  Future<UserModel?> checkAuthAndGet() async {
    try {
      final user = await _authService.getCurrentUser();
      state = AsyncValue.data(user);
      return user;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      return null;
    }
  }
}
