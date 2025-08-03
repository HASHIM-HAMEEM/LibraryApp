import 'package:flutter/material.dart';

class SubscriptionProvider with ChangeNotifier {
  SubscriptionStatus _status = SubscriptionStatus.active;
  DateTime _expiryDate = DateTime.now().add(const Duration(days: 30));
  String _planName = 'Basic Plan';
  
  SubscriptionStatus get status => _status;
  DateTime get expiryDate => _expiryDate;
  String get planName => _planName;
  
  bool get isExpiringSoon =>
      _status == SubscriptionStatus.active &&
      _expiryDate.isBefore(DateTime.now().add(const Duration(days: 7)));
  
  void updateSubscription({
    SubscriptionStatus? status,
    DateTime? expiryDate,
    String? planName,
  }) {
    _status = status ?? _status;
    _expiryDate = expiryDate ?? _expiryDate;
    _planName = planName ?? _planName;
    
    notifyListeners();
  }
  
  Future<void> fetchSubscriptionStatus() async {
    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));
      
      // In a real app, this would fetch from an API
      // For now, we'll keep the existing subscription data
      
      notifyListeners();
    } catch (e) {
      // Handle error
      print('Error fetching subscription: $e');
    }
  }
  
  Future<bool> renewSubscription() async {
    try {
      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));
      
      // In a real app, this would renew the subscription via an API
      // For now, we'll just return true to indicate success
      
      return true;
    } catch (e) {
      return false;
    }
  }
}

enum SubscriptionStatus { active, expired, pending }
