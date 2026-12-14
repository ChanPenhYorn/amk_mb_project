import 'package:amk_bank_project/domain/entities/location_entity.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'location_state.freezed.dart';

@freezed
abstract class LocationState with _$LocationState {
  const factory LocationState({
    @Default([]) List<LocationEntity> allLocations,
    @Default([]) List<LocationEntity> filteredLocations,
    @Default(LocationType.atm) LocationType selectedType,
    @Default('') String searchQuery,
    @Default(false) bool isLoading,
    String? error,
  }) = _LocationState;
}
