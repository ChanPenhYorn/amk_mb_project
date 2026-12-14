import 'package:amk_bank_project/data/datasources/location_remote_data_source.dart';
import 'package:amk_bank_project/data/repositories/location_repository_impl.dart';
import 'package:amk_bank_project/domain/entities/location_entity.dart';
import 'package:amk_bank_project/domain/repositories/location_repository.dart';
import 'package:amk_bank_project/domain/usecases/get_locations_usecase.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 1. Data Source Provider
final locationRemoteDataSourceProvider = Provider<LocationRemoteDataSource>((
  ref,
) {
  return LocationRemoteDataSourceImpl();
});

// 2. Repository Provider
final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  return LocationRepositoryImpl(
    remoteDataSource: ref.read(locationRemoteDataSourceProvider),
  );
});

// 3. Use Case Provider
final getLocationsProvider = Provider<GetLocations>((ref) {
  return GetLocations(ref.read(locationRepositoryProvider));
});
