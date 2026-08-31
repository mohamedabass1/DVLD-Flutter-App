import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/country_dto.dart';
import '../../data/repository/countries_repository.dart';

final countriesRepositoryProvider = Provider<CountriesRepository>((ref) => CountriesRepository());

/// Countries change rarely — a simple FutureProvider (cached automatically
/// by Riverpod, refresh via ref.invalidate) is enough; no need for a full
/// AsyncNotifier with mutations since Countries has no write endpoints.
final countriesListProvider = FutureProvider<List<CountryDto>>((ref) async {
  final result = await ref.read(countriesRepositoryProvider).getAll();
  return result.when(success: (data) => data, failure: (message) => throw Exception(message));
});
