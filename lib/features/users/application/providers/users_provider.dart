import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_result.dart';
import '../../data/models/user_dto.dart';
import '../../data/repository/users_repository.dart';

final usersRepositoryProvider = Provider<UsersRepository>((ref) => UsersRepository());

class UsersListNotifier extends AsyncNotifier<List<UserDto>> {
  @override
  Future<List<UserDto>> build() async {
    final result = await ref.read(usersRepositoryProvider).getAll();
    return result.when(success: (data) => data, failure: (message) => throw Exception(message));
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

final usersListProvider = AsyncNotifierProvider<UsersListNotifier, List<UserDto>>(UsersListNotifier.new);

final userByIdProvider = FutureProvider.family<UserDto, int>((ref, id) async {
  final result = await ref.read(usersRepositoryProvider).getById(id);
  return result.when(success: (data) => data, failure: (message) => throw Exception(message));
});

class UsersMutationNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<ApiResult<UserDto>> create({required int personId, required String username, required String password}) async {
    final result = await ref.read(usersRepositoryProvider).create(personId: personId, username: username, password: password);
    if (result is ApiSuccess<UserDto>) await ref.read(usersListProvider.notifier).refresh();
    return result;
  }

  Future<ApiResult<UserDto>> update(int id, {required String username}) async {
    final result = await ref.read(usersRepositoryProvider).update(id, username: username);
    if (result is ApiSuccess<UserDto>) {
      await ref.read(usersListProvider.notifier).refresh();
      ref.invalidate(userByIdProvider(id));
    }
    return result;
  }

  Future<ApiResult<void>> delete(int id) async {
    final result = await ref.read(usersRepositoryProvider).delete(id);
    if (result is ApiSuccess<void>) await ref.read(usersListProvider.notifier).refresh();
    return result;
  }

  Future<ApiResult<void>> activate(int id) async {
    final result = await ref.read(usersRepositoryProvider).activate(id);
    if (result is ApiSuccess<void>) {
      await ref.read(usersListProvider.notifier).refresh();
      ref.invalidate(userByIdProvider(id));
    }
    return result;
  }

  Future<ApiResult<void>> deactivate(int id) async {
    final result = await ref.read(usersRepositoryProvider).deactivate(id);
    if (result is ApiSuccess<void>) {
      await ref.read(usersListProvider.notifier).refresh();
      ref.invalidate(userByIdProvider(id));
    }
    return result;
  }

  Future<ApiResult<void>> changePassword(int id, {required String currentPassword, required String newPassword}) {
    return ref.read(usersRepositoryProvider).changePassword(id, currentPassword: currentPassword, newPassword: newPassword);
  }
}

final usersMutationProvider = NotifierProvider<UsersMutationNotifier, void>(UsersMutationNotifier.new);
