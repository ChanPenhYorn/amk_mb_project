import 'package:amk_bank_project/data/datasources/location_remote_data_source.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:amk_bank_project/data/repositories/location_repository_impl.dart';
import 'package:amk_bank_project/domain/entities/location_entity.dart';
import 'package:amk_bank_project/domain/repositories/location_repository.dart';
import 'package:amk_bank_project/domain/usecases/get_locations_usecase.dart';
import 'package:amk_bank_project/presentation/controllers/location/location_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'location_notifier.g.dart';

// Dependency Providers
final locationRemoteDataSourceProvider = Provider<LocationRemoteDataSource>((
  ref,
) {
  return LocationRemoteDataSourceImpl();
});

final locationRepositoryProvider = Provider<LocationRepository>((ref) {
  return LocationRepositoryImpl(
    remoteDataSource: ref.read(locationRemoteDataSourceProvider),
  );
});

final getLocationsUseCaseProvider = Provider<GetLocations>((ref) {
  return GetLocations(ref.read(locationRepositoryProvider));
});


@riverpod
class LocationNotifier extends _$LocationNotifier {
  @override
  LocationState build() {
    Future.microtask(() => _loadLocations());
    return const LocationState(isLoading: true);
  }

  Future<void> _loadLocations() async {
    print('LocationNotifier: _loadLocations started');
    state = state.copyWith(isLoading: true, error: null);
    try {
      final locations = await ref.read(getLocationsUseCaseProvider).call();
      print('LocationNotifier: Loaded ${locations.length} locations');
      for (var loc in locations) {
        print('Location: ${loc.name} - ${loc.type}');
      }
      state = state.copyWith(
        isLoading: false,
        allLocations: locations,
        filteredLocations: _applyFilters(
          locations,
          state.selectedType,
          state.searchQuery,
        ),
      );
    } catch (e, stack) {
      print('LocationNotifier Error: $e');
      print(stack);
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void selectType(LocationType type) {
    if (state.selectedType == type) return;
    state = state.copyWith(
      selectedType: type,
      filteredLocations: _applyFilters(
        state.allLocations,
        type,
        state.searchQuery,
      ),
    );
  }

  void search(String query) async {
    if (state.searchQuery == query) return;

    state = state.copyWith(
      searchQuery: query,
      filteredLocations: _applyFilters(
        state.allLocations,
        state.selectedType,
        query,
      ),
    );
  }

  List<LocationEntity> _applyFilters(
    List<LocationEntity> locations,
    LocationType type,
    String query,
  ) {
    return locations.where((loc) {
      final matchesType = loc.type == type;
      final matchesQuery =
          loc.name.toLowerCase().contains(query.toLowerCase()) ||
          loc.address.toLowerCase().contains(query.toLowerCase());
      return matchesType && matchesQuery;
    }).toList();
  }
}
