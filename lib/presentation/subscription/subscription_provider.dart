import 'package:flutter/material.dart';

class SubscriptionProvider extends ChangeNotifier {
  bool _isPremium = false;
  bool get isPremium => _isPremium;

  void togglePremium() {
    _isPremium = !_isPremium;
    notifyListeners();
  }

  // Mock purchase logic
  Future<void> purchasePremium() async {
    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));
    _isPremium = true;
    notifyListeners();
  }
}
