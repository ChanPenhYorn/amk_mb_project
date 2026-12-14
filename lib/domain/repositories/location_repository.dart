import 'package:amk_bank_project/domain/entities/location_entity.dart';

abstract class LocationRepository {
  Future<List<LocationEntity>> getLocations();
}
