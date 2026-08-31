import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../applications/data/models/application_dto.dart';
import '../../../licenses/data/models/license_dto.dart';
import '../../data/models/dashboard_dto.dart';
import '../../data/repository/dashboard_repository.dart';

final dashboardRepositoryProvider = Provider<DashboardRepository>((ref) => DashboardRepository());

final dashboardStatisticsProvider = FutureProvider<DashboardDto>((ref) async {
  final result = await ref.read(dashboardRepositoryProvider).getStatistics();
  return result.when(success: (data) => data, failure: (message) => throw Exception(message));
});

final recentApplicationsProvider = FutureProvider<List<ApplicationDto>>((ref) async {
  final result = await ref.read(dashboardRepositoryProvider).getRecentApplications();
  return result.when(success: (data) => data, failure: (message) => throw Exception(message));
});

final recentLicensesProvider = FutureProvider<List<LicenseDto>>((ref) async {
  final result = await ref.read(dashboardRepositoryProvider).getRecentLicenses();
  return result.when(success: (data) => data, failure: (message) => throw Exception(message));
});
