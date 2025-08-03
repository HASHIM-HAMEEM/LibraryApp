import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../models/user_model.dart' as models;

class UserProvider with ChangeNotifier {
  models.User? _user;
  
  models.User? get user => _user;
  
  UserProvider() {
    _loadUser();
  }
  

  
  Future<void> _loadUser() async {
    try {
      // Check if Hive is initialized and box is available
      if (!Hive.isBoxOpen('userBox')) {
        await Hive.openBox('userBox');
      }
      
      final userBox = Hive.box('userBox');
      final userData = userBox.get('currentUser');
      if (userData != null) {
        _user = models.User.fromJson(Map<String, dynamic>.from(userData));
        notifyListeners();
      }
    } catch (e) {
      // Handle error gracefully
      print('Error loading user: $e');
      // Don't throw error, just continue with null user
    }
  }
  
  Future<void> updateUser(models.User updatedUser) async {
    _user = updatedUser;
    
    try {
      // Save to Hive
      if (!Hive.isBoxOpen('userBox')) {
        await Hive.openBox('userBox');
      }
      final userBox = Hive.box('userBox');
      await userBox.put('currentUser', updatedUser.toJson());
    } catch (e) {
      print('Error saving user to Hive: $e');
    }
    
    notifyListeners();
  }
  
  Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? profileImage,
    String? role,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
  }) async {
    if (_user != null) {
      _user = _user!.copyWith(
        name: name ?? _user!.name,
        email: email ?? _user!.email,
        phone: phone ?? _user!.phone,
        profileImage: profileImage ?? _user!.profileImage,
        role: role ?? _user!.role,
        status: status ?? _user!.status,
        createdAt: createdAt ?? _user!.createdAt,
        updatedAt: updatedAt ?? _user!.updatedAt,
        isActive: isActive ?? _user!.isActive,
      );
      
      // Save to Hive
      try {
        if (!Hive.isBoxOpen('userBox')) {
          await Hive.openBox('userBox');
        }
        final userBox = Hive.box('userBox');
        await userBox.put('currentUser', _user!.toJson());
      } catch (e) {
        print('Error saving user profile to Hive: $e');
      }
      
      notifyListeners();
    }
  }
}
