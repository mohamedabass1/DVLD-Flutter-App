import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_result.dart';
import '../../data/models/person_dto.dart';
import '../../data/models/person_form_data.dart';
import '../../data/repository/people_repository.dart';

final peopleRepositoryProvider = Provider<PeopleRepository>((ref) => PeopleRepository());

/// List of all people. AsyncNotifier so we can refresh/mutate after
/// create/update/delete without leaving the UI in a stale state.
class PeopleListNotifier extends AsyncNotifier<List<PersonDto>> {
  @override
  Future<List<PersonDto>> build() async {
    final result = await ref.read(peopleRepositoryProvider).getAll();
    return result.when(success: (data) => data, failure: (message) => throw Exception(message));
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

final peopleListProvider = AsyncNotifierProvider<PeopleListNotifier, List<PersonDto>>(PeopleListNotifier.new);

/// Single person by id — used by details/edit screens.
final personByIdProvider = FutureProvider.family<PersonDto, int>((ref, id) async {
  final result = await ref.read(peopleRepositoryProvider).getById(id);
  return result.when(success: (data) => data, failure: (message) => throw Exception(message));
});

/// Handles create/update/delete/image mutations and reports ApiResult back
/// to the calling screen so it can show a SnackBar (Section 7).
class PeopleMutationNotifier extends Notifier<void> {
  @override
  void build() {}

  Future<ApiResult<PersonDto>> create(PersonFormData data) async {
    final result = await ref.read(peopleRepositoryProvider).create(data);
    if (result is ApiSuccess<PersonDto>) {
      await ref.read(peopleListProvider.notifier).refresh();
    }
    return result;
  }

  Future<ApiResult<PersonDto>> update(int id, PersonFormData data) async {
    final result = await ref.read(peopleRepositoryProvider).update(id, data);
    if (result is ApiSuccess<PersonDto>) {
      await ref.read(peopleListProvider.notifier).refresh();
      ref.invalidate(personByIdProvider(id));
    }
    return result;
  }

  Future<ApiResult<void>> delete(int id) async {
    final result = await ref.read(peopleRepositoryProvider).delete(id);
    if (result is ApiSuccess<void>) {
      await ref.read(peopleListProvider.notifier).refresh();
    }
    return result;
  }
}

final peopleMutationProvider = NotifierProvider<PeopleMutationNotifier, void>(PeopleMutationNotifier.new);
