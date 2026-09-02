import 'package:flutter/foundation.dart';

enum AppRole { customer, rider, vendor, admin }

class AppRoleViewModel extends ChangeNotifier {
  AppRole _currentRole = AppRole.customer;

  AppRole get currentRole => _currentRole;

  bool get isCustomer => _currentRole == AppRole.customer;
  bool get isRider => _currentRole == AppRole.rider;
  bool get isVendor => _currentRole == AppRole.vendor;
  bool get isAdmin => _currentRole == AppRole.admin;

  void switchRole(AppRole newRole) {
    if (_currentRole != newRole) {
      _currentRole = newRole;
      notifyListeners();
    }
  }
}
