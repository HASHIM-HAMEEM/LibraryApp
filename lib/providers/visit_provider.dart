import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/visit_model.dart';
import '../services/firebase_service.dart';

class VisitProvider with ChangeNotifier {
  List<Visit> _visits = [];
  bool _isLoading = false;
  String? _errorMessage;
  
  List<Visit> get visits => _visits;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Visit? get lastVisit => _visits.isNotEmpty ? _visits.first : null;
  
  VisitProvider() {
    _loadVisits();
  }
  
  Future<void> _loadVisits() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      // Load from Hive
      final box = Hive.box('userBox');
      final visitsData = box.get('visits');
      
      if (visitsData != null && visitsData is List) {
        _visits = visitsData
            .map((data) => Visit.fromJson(Map<String, dynamic>.from(data)))
            .toList()
            .reversed
            .toList();
      } else {
        // No visits data available
        _visits = [];
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Failed to load visits';
      notifyListeners();
    }
  }
  
  Future<void> fetchVisits() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      // Get current user ID
      String? userId = FirebaseService.getCurrentUserId();
      
      if (userId != null) {
        // Fetch visits from Firebase
        final visitsData = await FirebaseService.getUserVisits(userId);
        
        // Convert Firebase data to Visit objects
        _visits = visitsData.map((data) {
          return Visit(
            id: data['id'] as String? ?? '',
            entryTime: _parseTimestamp(data['timestamp'] ?? data['entry_time']),
            exitTime: data['exit_time'] != null 
                ? _parseTimestamp(data['exit_time'])
                : null,
            duration: data['duration'] != null
                ? Duration(minutes: data['duration'] as int)
                : Duration.zero,
          );
        }).toList();
        
        // Sort by entry time (most recent first)
        _visits.sort((a, b) => b.entryTime.compareTo(a.entryTime));
        
        // Save to Hive for offline access
        if (!Hive.isBoxOpen('userBox')) {
          await Hive.openBox('userBox');
        }
        final box = Hive.box('userBox');
        await box.put('visits', _visits.map((v) => v.toJson()).toList());
      } else {
        // No user logged in, show empty visits
        _visits = [];
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      print('Error fetching visits: $e');
      _isLoading = false;
      _errorMessage = 'Failed to fetch visits: ${e.toString()}';
      notifyListeners();
    }
  }
  
  Future<bool> addVisit(Visit visit) async {
    try {
      _visits.insert(0, visit);
      
      // Save to Hive
      final box = Hive.box('userBox');
      await box.put('visits', _visits.map((v) => v.toJson()).toList());
      
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
  
  Future<bool> updateVisit(Visit visit) async {
    try {
      final index = _visits.indexWhere((v) => v.id == visit.id);
      if (index != -1) {
        _visits[index] = visit;
        
        // Save to Hive
        final box = Hive.box('userBox');
        await box.put('visits', _visits.map((v) => v.toJson()).toList());
        
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
  
  // Helper method to parse Firebase Timestamp objects
  DateTime _parseTimestamp(dynamic timestamp) {
    if (timestamp == null) {
      return DateTime.now();
    }
    
    if (timestamp is Timestamp) {
      return timestamp.toDate();
    }
    
    if (timestamp is String) {
      try {
        return DateTime.parse(timestamp);
      } catch (e) {
        print('Error parsing timestamp string: $e');
        return DateTime.now();
      }
    }
    
    if (timestamp is DateTime) {
      return timestamp;
    }
    
    print('Unknown timestamp type: ${timestamp.runtimeType}');
    return DateTime.now();
  }
}


