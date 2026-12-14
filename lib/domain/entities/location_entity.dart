enum LocationType { atm, branch, agent, merchant }

class LocationEntity {
  final String id;
  final String name;
  final String address;
  final double distance;
  final String phoneNumber;
  final double latitude;
  final double longitude;
  final LocationType type;
  final String status;
  final String workingHours;

  LocationEntity({
    required this.id,
    required this.name,
    required this.address,
    required this.distance,
    required this.phoneNumber,
    required this.latitude,
    required this.longitude,
    required this.type,
    required this.status,
    required this.workingHours,
  });
}
