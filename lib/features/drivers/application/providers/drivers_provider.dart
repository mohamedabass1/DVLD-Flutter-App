import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../licenses/data/models/license_dto.dart';
import '../../data/models/driver_dto.dart';
import '../../data/repository/drivers_repository.dart';

final driversRepositoryProvider = Provider<DriversRepository>((ref) => DriversRepository());

class DriversListNotifier extends AsyncNotifier<List<DriverDto>> {
  @override
  Future<List<DriverDto>> build() async {
    final result = await ref.read(driversRepositoryProvider).getAll();
    return result.when(success: (data) => data, failure: (message) => throw Exception(message));
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

final driversListProvider = AsyncNotifierProvider<DriversListNotifier, List<DriverDto>>(DriversListNotifier.new);

final driverByIdProvider = FutureProvider.family<DriverDto, int>((ref, id) async {
  final result = await ref.read(driversRepositoryProvider).getById(id);
  return result.when(success: (data) => data, failure: (message) => throw Exception(message));
});

final driverLicensesProvider = FutureProvider.family<List<LicenseDto>, int>((ref, driverId) async {
  final result = await ref.read(driversRepositoryProvider).getLicenses(driverId);
  return result.when(success: (data) => data, failure: (message) => throw Exception(message));
});
