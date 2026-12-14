import 'package:amk_bank_project/data/datasources/location_remote_data_source.dart';
import 'package:amk_bank_project/domain/entities/location_entity.dart';
import 'package:amk_bank_project/domain/repositories/location_repository.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationRemoteDataSource remoteDataSource;

  LocationRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<LocationEntity>> getLocations() async {
    final locationModels = await remoteDataSource.getLocations();
    return locationModels.map((model) => model.toEntity()).toList();
  }
}
