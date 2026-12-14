import 'package:amk_bank_project/domain/entities/location_entity.dart';
import 'package:amk_bank_project/domain/repositories/location_repository.dart';

class GetLocations {
  final LocationRepository repository;

  GetLocations(this.repository);

  Future<List<LocationEntity>> call() async {
    return await repository.getLocations();
  }
}
