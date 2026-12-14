import 'package:amk_bank_project/data/models/location_model.dart';

abstract class LocationRemoteDataSource {
  Future<List<LocationModel>> getLocations();
}

class LocationRemoteDataSourceImpl implements LocationRemoteDataSource {
  @override
  Future<List<LocationModel>> getLocations() async {
    // Mock data
    await Future.delayed(const Duration(seconds: 1));
    return [
      const LocationModel(
        id: '1',
        name: 'ATM Head office',
        address:
            'Phum 1 village Tumnob Tuek commune Boeng Keng Kang district Phnom Penh',
        distance: 1.2,
        phoneNumber: '023 212 345',
        latitude: 11.5448729,
        longitude: 104.9159981,
        type: 'atm',
        status: '24h/7 days',
        workingHours: '24 Hours',
      ),
      const LocationModel(
        id: '2',
        name: 'ATM Branch Psar Derm Kar',
        address:
            'Other village Phsar Daeum Kor commune Tuol Kouk district Phnom Penh',
        distance: 3.2,
        phoneNumber: '063 963 888',
        latitude: 11.560413,
        longitude: 104.895315,
        type: 'atm',
        status: '24/7',
        workingHours: '24 Hours',
      ),
      const LocationModel(
        id: '3',
        name: 'ATM Branch Boeung Kak Mouy',
        address: 'Boeung Kak Mouy, Tuol Kouk, Phnom Penh',
        distance: 5.2,
        phoneNumber: '053 952 888',
        latitude: 11.583091,
        longitude: 104.895326,
        type: 'atm',
        status: '24/7',
        workingHours: '24 Hours',
      ),
      const LocationModel(
        id: '4',
        name: 'AMK Head Office (Branch)',
        address: 'Phum 1 village Tumnob Tuek commune Boeng Keng Kang',
        distance: 1.2,
        phoneNumber: '042 941 888',
        latitude: 11.5445,
        longitude: 104.9160,
        type: 'branch',
        status: 'Open',
        workingHours: '8:00 AM - 4:00 PM',
      ),
      const LocationModel(
        id: '5',
        name: 'Central Market Agent',
        address: 'Central Market, Phnom Penh',
        distance: 2.5,
        phoneNumber: '034 933 888',
        latitude: 11.5696,
        longitude: 104.9213,
        type: 'agent',
        status: 'Open',
        workingHours: '7:00 AM - 5:00 PM',
      ),
    ];
  }
}
