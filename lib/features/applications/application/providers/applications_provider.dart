import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_result.dart';
import '../../data/models/application_dto.dart';
import '../../data/repository/applications_repository.dart';

final applicationsRepositoryProvider = Provider<ApplicationsRepository>((ref) => ApplicationsRepository());

enum ApplicationsFilter { all, pending, approved, rejected }

/// Single AsyncNotifier parameterized by filter, so the same list screen
/// can show "All / Pending / Approved / Rejected" tabs without four
/// duplicated notifiers.
class ApplicationsListNotifier extends FamilyAsyncNotifier<List<ApplicationDto>, ApplicationsFilter> {
  @override
  Future<List<ApplicationDto>> build(ApplicationsFilter arg) async {
    final repo = ref.read(applicationsRepositoryProvider);
    final result = switch (arg) {
      ApplicationsFilter.all => await repo.getAll(),
      ApplicationsFilter.pending => await repo.getPending(),
      ApplicationsFilter.approved => await repo.getApproved(),
      ApplicationsFilter.rejected => await repo.getRejected(),
    };
    return result.when(success: (data) => data, failure: (message) => throw Exception(message));
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

final applicationsListProvider =
    AsyncNotifierProvider.family<ApplicationsListNotifier, List<ApplicationDto>, ApplicationsFilter>(
  ApplicationsListNotifier.new,
);

final applicationByIdProvider = FutureProvider.family<ApplicationDto, int>((ref, id) async {
  final result = await ref.read(applicationsRepositoryProvider).getById(id);
  return result.when(success: (data) => data, failure: (message) => throw Exception(message));
});

final applicationsByPersonProvider = FutureProvider.family<List<ApplicationDto>, int>((ref, personId) async {
  final result = await ref.read(applicationsRepositoryProvider).getByPerson(personId);
  return result.when(success: (data) => data, failure: (message) => throw Exception(message));
});

/// Invalidates every filter tab + relevant details after a mutation, since
/// approving/rejecting an application moves it between the pending/approved/
/// rejected buckets.
class ApplicationsMutationNotifier extends Notifier<void> {
  @override
  void build() {}

  void _invalidateAll(int applicationId) {
    for (final filter in ApplicationsFilter.values) {
      ref.invalidate(applicationsListProvider(filter));
    }
    ref.invalidate(applicationByIdProvider(applicationId));
  }

  Future<ApiResult<ApplicationDto>> create({
    required int personId,
    required int licenseClassId,
    required int createdByUserId,
  }) async {
    final result = await ref.read(applicationsRepositoryProvider).create(
          personId: personId,
          licenseClassId: licenseClassId,
          createdByUserId: createdByUserId,
        );
    if (result is ApiSuccess<ApplicationDto>) {
      ref.invalidate(applicationsListProvider(ApplicationsFilter.all));
      ref.invalidate(applicationsListProvider(ApplicationsFilter.pending));
      ref.invalidate(applicationsByPersonProvider(personId));
    }
    return result;
  }

  Future<ApiResult<void>> approve(int id) async {
    final result = await ref.read(applicationsRepositoryProvider).approve(id);
    if (result is ApiSuccess<void>) _invalidateAll(id);
    return result;
  }

  Future<ApiResult<void>> reject(int id) async {
    final result = await ref.read(applicationsRepositoryProvider).reject(id);
    if (result is ApiSuccess<void>) _invalidateAll(id);
    return result;
  }
}

final applicationsMutationProvider = NotifierProvider<ApplicationsMutationNotifier, void>(
  ApplicationsMutationNotifier.new,
);
