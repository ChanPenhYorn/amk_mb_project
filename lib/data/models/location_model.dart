import 'package:amk_bank_project/domain/entities/location_entity.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'location_model.freezed.dart';

@freezed
abstract class LocationModel with _$LocationModel {
  const LocationModel._();

  const factory LocationModel({
    required String id,
    required String name,
    required String address,
    required double distance,
    required String phoneNumber,
    required double latitude,
    required double longitude,
    required String type,
    required String status,
    required String workingHours,
  }) = _LocationModel;

  LocationEntity toEntity() {
    return LocationEntity(
      id: id,
      name: name,
      address: address,
      distance: distance,
      phoneNumber: phoneNumber,
      latitude: latitude,
      longitude: longitude,
      type: _mapStringToLocationType(type),
      status: status,
      workingHours: workingHours,
    );
  }

  LocationType _mapStringToLocationType(String type) {
    switch (type.toLowerCase()) {
      case 'atm':
        return LocationType.atm;
      case 'branch':
        return LocationType.branch;
      case 'agent':
        return LocationType.agent;
      case 'merchant':
        return LocationType.merchant;
      default:
        return LocationType.branch; // Default fallback
    }
  }
}
