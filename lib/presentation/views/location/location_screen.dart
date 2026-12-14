import 'dart:async';

import 'package:amk_bank_project/core/utils/app_colors.dart';
import 'package:amk_bank_project/presentation/controllers/location/location_notifier.dart'; // Import Notifier
import 'package:amk_bank_project/domain/entities/location_entity.dart'; // Import Entity
import 'package:amk_bank_project/core/shared/app_font.dart';
import 'package:amk_bank_project/presentation/widgets/app_textformfield_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:skeletonizer/skeletonizer.dart';

class LocationScreen extends ConsumerStatefulWidget {
  const LocationScreen({super.key});

  @override
  ConsumerState<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends ConsumerState<LocationScreen> {
  final Completer<GoogleMapController> _controller = Completer();
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  static const CameraPosition _kPhnomPenh = CameraPosition(
    target: LatLng(11.5564, 104.9282),
    zoom: 13.5,
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch the provider. state is LocationState.
    final state = ref.watch(locationProvider);
    final notifier = ref.read(locationProvider.notifier);

    return Scaffold(
      appBar: _buildAppBar(notifier),
      body: Column(
        children: [
          // Filter Tabs
          _buildFilterTabs(
            state.selectedType,
            notifier,
          ), // state has selectedType

          Expanded(
            child: Stack(
              children: [
                // Google Map
                GoogleMap(
                  mapType: MapType.normal,
                  initialCameraPosition: _kPhnomPenh,
                  myLocationEnabled: true,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  markers: state.filteredLocations.map((loc) {
                    return Marker(
                      markerId: MarkerId(loc.id),
                      position: LatLng(loc.latitude, loc.longitude),
                      infoWindow: InfoWindow(
                        title: loc.name,
                        snippet: loc.address,
                      ),
                      icon: BitmapDescriptor.defaultMarkerWithHue(
                        _getMarkerHue(loc.type),
                      ),
                    );
                  }).toSet(),
                  onMapCreated: (GoogleMapController controller) {
                    _controller.complete(controller);
                  },
                ),

                // Search Results List (Overlay)
                if (_isSearching && _searchController.text.isNotEmpty)
                  Container(
                    color: Colors.white,
                    child: ListView.builder(
                      itemCount: state.filteredLocations.length,
                      padding: const EdgeInsets.only(bottom: 80),
                      itemBuilder: (context, index) {
                        return Skeletonizer(
                          enabled: state.isLoading,
                          child: LocationCard(
                            location: state.filteredLocations[index],
                          ),
                        );
                      },
                    ),
                  ),

                if (state.isLoading)
                  const Center(child: CircularProgressIndicator()),

                // Near Me FAB
                Positioned(
                  bottom: 30,
                  right: 20,
                  child: FloatingActionButton.extended(
                    onPressed: () async {
                      final GoogleMapController controller =
                          await _controller.future;
                      controller.animateCamera(
                        CameraUpdate.newCameraPosition(
                          const CameraPosition(
                            target: LatLng(11.5448729, 104.9159981),
                            zoom: 15,
                          ),
                        ),
                      );
                    },
                    backgroundColor: Colors.white,
                    label: Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          color: AppColors.amkPrimary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Near Me',
                          style: AppFont.bold(
                            fontSizeValue: 14,
                            color: AppColors.amkPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(LocationNotifier notifier) {
    if (_isSearching) {
      return AppBar(
        // backgroundColor: AppColors.amkPrimary,
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 0,

        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColors.amkPrimary),
          onPressed: () {
            setState(() {
              _isSearching = false;
              _searchController.clear();
              notifier.search('');
            });
          },
        ),
        title: Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: AppTextformfieldWidget(
            controller: _searchController,
            fillColor: AppColors.amkPrimary,

            isRequried: false,

            textStyle: Theme.of(
              context,
            ).textTheme.bodyMedium!.copyWith(color: Colors.white),

            onChanged: (val) => notifier.search(val),
            prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
            suffixIcon: IconButton(
              icon: Icon(Icons.cancel, color: Colors.grey[400], size: 20),
              onPressed: () {
                _searchController.clear();
                notifier.search('');
              },
            ),
          ),
        ),
        // Layout note: AppBar title replaces the center content. Actions are to the right.
        // Mockup shows close button inside the field. So we don't need actions outside.
      );
    }

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios, color: AppColors.amkPrimary),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'Locate AMK',
        style: AppFont.bold(fontSizeValue: 18, color: Colors.black),
      ),
      centerTitle: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.search, color: AppColors.amkPrimary),
          onPressed: () {
            setState(() {
              _isSearching = true;
            });
          },
        ),
      ],
    );
  }

  Widget _buildFilterTabs(
    LocationType selectedType,
    LocationNotifier notifier,
  ) {
    return Container(
      color: AppColors.amkPrimary,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: LocationType.values.map((type) {
            final isSelected = selectedType == type;
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: () => notifier.selectType(type),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xff992E5B) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? Colors.transparent
                          : Colors.grey[300]!,
                    ),
                  ),
                  child: Text(
                    _getTypeName(type),
                    style: AppFont.medium(
                      fontSizeValue: 14,
                      color: isSelected ? Colors.white : Colors.black,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  String _getTypeName(LocationType type) {
    switch (type) {
      case LocationType.atm:
        return 'ATMs';
      case LocationType.branch:
        return 'Branches';
      case LocationType.agent:
        return 'Agents';
      case LocationType.merchant:
        return 'Merchants';
    }
  }

  double _getMarkerHue(LocationType type) {
    switch (type) {
      case LocationType.atm:
        return BitmapDescriptor.hueRed;
      case LocationType.branch:
        return BitmapDescriptor.hueBlue;
      case LocationType.agent:
        return BitmapDescriptor.hueGreen;
      case LocationType.merchant:
        return BitmapDescriptor.hueOrange;
    }
  }
}

class LocationCard extends StatelessWidget {
  final LocationEntity location;

  const LocationCard({super.key, required this.location});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  location.name,
                  style: AppFont.bold(fontSizeValue: 16, color: Colors.black),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '${location.distance} km', // Ensure distance is string if Model says double, Entity says ?? Entity says double now.
                style: AppFont.regular(fontSizeValue: 14, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            location.status,
            style: AppFont.medium(fontSizeValue: 14, color: Colors.grey[600]!),
          ),
          const SizedBox(height: 8),
          Text(
            location.address,
            style: AppFont.regular(fontSizeValue: 14, color: Colors.grey[600]!),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 40,
            child: ElevatedButton.icon(
              onPressed: () {
                // Get directions
              },
              icon: const Icon(Icons.directions, color: Colors.white, size: 20),
              label: const Text('Get Direction'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff992E5B),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
