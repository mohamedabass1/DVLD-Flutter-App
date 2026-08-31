import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_result.dart';
import '../../data/models/license_dto.dart';
import '../../data/repository/licenses_repository.dart';

final licensesRepositoryProvider = Provider<LicensesRepository>((ref) => LicensesRepository());

enum LicensesFilter { all, active, inactive }

class LicensesListNotifier extends FamilyAsyncNotifier<List<LicenseDto>, LicensesFilter> {
  @override
  Future<List<LicenseDto>> build(LicensesFilter arg) async {
    final repo = ref.read(licensesRepositoryProvider);
    final result = switch (arg) {
      LicensesFilter.all => await repo.getAll(),
      LicensesFilter.active => await repo.getActive(),
      LicensesFilter.inactive => await repo.getInactive(),
    };
    return result.when(success: (data) => data, failure: (message) => throw Exception(message));
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

final licensesListProvider =
    AsyncNotifierProvider.family<LicensesListNotifier, List<LicenseDto>, LicensesFilter>(LicensesListNotifier.new);

final licenseByIdProvider = FutureProvider.family<LicenseDto, int>((ref, id) async {
  final result = await ref.read(licensesRepositoryProvider).getById(id);
  return result.when(success: (data) => data, failure: (message) => throw Exception(message));
});

final licensesByDriverProvider = FutureProvider.family<List<LicenseDto>, int>((ref, driverId) async {
  final result = await ref.read(licensesRepositoryProvider).getByDriver(driverId);
  return result.when(success: (data) => data, failure: (message) => throw Exception(message));
});

class LicensesMutationNotifier extends Notifier<void> {
  @override
  void build() {}

  void _invalidateAll() {
    for (final filter in LicensesFilter.values) {
      ref.invalidate(licensesListProvider(filter));
    }
  }

  Future<ApiResult<LicenseDto>> issue({required int applicationId, required int createdByUserId}) async {
    final result =
        await ref.read(licensesRepositoryProvider).issue(applicationId: applicationId, createdByUserId: createdByUserId);
    if (result is ApiSuccess<LicenseDto>) _invalidateAll();
    return result;
  }

  Future<ApiResult<void>> deactivate(int id) async {
    final result = await ref.read(licensesRepositoryProvider).deactivate(id);
    if (result is ApiSuccess<void>) {
      _invalidateAll();
      ref.invalidate(licenseByIdProvider(id));
    }
    return result;
  }
}

final licensesMutationProvider = NotifierProvider<LicensesMutationNotifier, void>(LicensesMutationNotifier.new);
