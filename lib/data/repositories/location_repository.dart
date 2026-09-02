import 'package:flutter/foundation.dart';
import '../models/order_model.dart';
import '../services/mock_data_service.dart';

class LocationRepository extends ChangeNotifier {
  final List<DeliveryAddress> _savedAddresses = List.from(MockDataService.sampleAddresses);
  late DeliveryAddress _activeAddress;

  LocationRepository() {
    _activeAddress = _savedAddresses.first;
  }

  List<DeliveryAddress> get savedAddresses => List.unmodifiable(_savedAddresses);
  DeliveryAddress get activeAddress => _activeAddress;

  void selectAddress(DeliveryAddress address) {
    _activeAddress = address;
    notifyListeners();
  }

  void addAddressObject(DeliveryAddress newAddress) {
    _savedAddresses.insert(0, newAddress);
    _activeAddress = newAddress;
    notifyListeners();
  }

  void addCustomAddress({
    required String label,
    required String fullAddress,
    required String area,
    String? buildingOrApartment,
    String? instructions,
    required double latitude,
    required double longitude,
  }) {
    final newAddress = DeliveryAddress(
      id: 'addr_${DateTime.now().millisecondsSinceEpoch}',
      label: label,
      fullAddress: fullAddress,
      area: area,
      buildingOrApartment: buildingOrApartment,
      instructions: instructions,
      latitude: latitude,
      longitude: longitude,
    );

    addAddressObject(newAddress);
  }

  void deleteAddress(String id) {
    if (_savedAddresses.length > 1) {
      _savedAddresses.removeWhere((a) => a.id == id);
      if (_activeAddress.id == id) {
        _activeAddress = _savedAddresses.first;
      }
      notifyListeners();
    }
  }
}
