import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/license_class_dto.dart';
import '../../data/repository/license_classes_repository.dart';

final licenseClassesRepositoryProvider = Provider<LicenseClassesRepository>((ref) => LicenseClassesRepository());

final licenseClassesListProvider = FutureProvider<List<LicenseClassDto>>((ref) async {
  final result = await ref.read(licenseClassesRepositoryProvider).getAll();
  return result.when(success: (data) => data, failure: (message) => throw Exception(message));
});
