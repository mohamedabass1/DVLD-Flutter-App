import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/login_response_dto.dart';
import '../../data/repository/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());

/// Holds the current local session (null = logged out).
/// AsyncValue models three states cleanly: loading (restoring session on
/// startup), data (LoginResponseDto? — null means logged out), error.
class AuthNotifier extends AsyncNotifier<LoginResponseDto?> {
  @override
  Future<LoginResponseDto?> build() async {
    return ref.read(authRepositoryProvider).restoreSession();
  }

  Future<String?> login(String username, String password) async {
    state = const AsyncLoading();
    final result = await ref.read(authRepositoryProvider).login(username: username, password: password);
    return result.when(
      success: (dto) {
        state = AsyncData(dto);
        return null; // no error
      },
      failure: (message) {
        state = const AsyncData(null);
        return message;
      },
    );
  }

  Future<void> logout() async {
    await ref.read(authRepositoryProvider).logout();
    state = const AsyncData(null);
  }
}

final authProvider = AsyncNotifierProvider<AuthNotifier, LoginResponseDto?>(AuthNotifier.new);

/// Convenience: true once we know for sure the user is logged in.
final isLoggedInProvider = Provider<bool>((ref) {
  final auth = ref.watch(authProvider);
  return auth.valueOrNull != null;
});
