import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hive/hive.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import 'dart:io';

import '../services/firebase_service.dart';
import '../models/user_model.dart' as models;
import '../models/user_profile_model.dart';

class AuthProvider with ChangeNotifier {
  User? _firebaseUser;
  models.User? _currentUser;
  UserProfile? _userProfile;
  bool _isLoading = false;
  bool _isLoggedIn = false;
  String? _errorMessage;
  StreamSubscription<UserProfile?>? _profileSubscription;

  // Getters
  User? get firebaseUser => _firebaseUser;
  models.User? get currentUser => _currentUser;
  UserProfile? get userProfile => _userProfile;
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    initializeAuth();
  }

  // Initialize authentication state
  Future<void> initializeAuth() async {
    print('AuthProvider: initializeAuth started');
    _isLoading = true;
    notifyListeners();

    try {
      // Listen to Firebase auth state changes
      FirebaseAuth.instance.authStateChanges().listen((User? user) {
        _firebaseUser = user;
        _isLoggedIn = user != null;
        
        if (user != null) {
          _loadUserProfile(user.uid);
        } else {
          _currentUser = null;
          _userProfile = null;
          _profileSubscription?.cancel();
        }
        
        notifyListeners();
      });

      // Check for remembered login
      SharedPreferences prefs = await SharedPreferences.getInstance();
      bool rememberMe = prefs.getBool('remember_me') ?? false;
      
      if (!rememberMe && FirebaseAuth.instance.currentUser != null) {
        await logout();
      } else if (FirebaseAuth.instance.currentUser != null) {
        await _loadUserData();
      }
    } catch (e) {
      print('AuthProvider: Error in initializeAuth: $e');
      _errorMessage = 'Failed to initialize auth: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
      print('AuthProvider: initializeAuth completed');
    }
  }

  // Load user profile with real-time updates
  void _loadUserProfile(String userId) {
    _profileSubscription?.cancel();
    _profileSubscription = FirebaseService.getUserProfileModelStream(userId).listen(
      (UserProfile? profile) {
        _userProfile = profile;
        if (profile != null) {
          _currentUser = models.User(
            id: profile.id,
            name: profile.name,
            email: profile.email,
            phone: profile.phone,
            role: profile.role,
            status: profile.status,
            isActive: profile.isActive,
            profileImage: profile.profilePictureUrl,
            createdAt: profile.createdAt,
            updatedAt: profile.updatedAt,
          );
          
          // Save to local storage
          _saveUserToLocal(_currentUser!);
        }
        notifyListeners();
      },
      onError: (error) {
        print('Error loading user profile: $error');
        _errorMessage = 'Error loading user profile: $error';
        notifyListeners();
      },
    );
  }

  // Load user data from Firebase
  Future<void> _loadUserData() async {
    print('AuthProvider: _loadUserData started');
    try {
      String? userId = FirebaseService.getCurrentUserId();
      print('AuthProvider: Firebase userId = $userId');
      
      if (userId != null) {
        final userData = await FirebaseService.getUserProfileData(userId);
        print('AuthProvider: Firestore userData = $userData');
        
        if (userData != null) {
          _currentUser = models.User(
            id: userId,
            name: userData['name'] as String? ?? '',
            email: userData['email'] as String? ?? '',
            phone: userData['phone'] as String?,
            role: userData['role'] as String? ?? 'student',
            status: userData['status'] as String? ?? 'pending',
            isActive: userData['is_active'] as bool? ?? false,
            profileImage: userData['profile_picture_url'] as String?,
            createdAt: _parseTimestamp(userData['created_at']),
            updatedAt: _parseTimestamp(userData['updated_at']),
          );
          _isLoggedIn = true;
          
          // Save to local storage
          await _saveUserToLocal(_currentUser!);
          
          print('AuthProvider: User data loaded successfully');
        } else {
          print('AuthProvider: No user data found in Firestore');
        }
      } else {
        print('AuthProvider: No Firebase user ID available');
      }
    } catch (e) {
      print('AuthProvider: Error in _loadUserData: $e');
      _errorMessage = 'Failed to load user data: $e';
    }
  }

  // Save user to local storage
  Future<void> _saveUserToLocal(models.User user) async {
    try {
      final userBox = await Hive.openBox('userBox');
      await userBox.put('currentUser', user.toJson());
      print('AuthProvider: User data saved to Hive');
    } catch (e) {
      print('AuthProvider: Error saving to Hive: $e');
    }
  }

  // Register new user
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await FirebaseService.signUp(
        email: email,
        password: password,
        name: name,
        phone: phone,
      );

      if (result != null) {
        // Don't log in immediately - user needs admin approval
        await FirebaseService.signOut();
        
        return {
          'success': true,
          'message': 'Registration successful! Please wait for admin approval.',
          'status': 'pending',
          'uid': result['uid'],
        };
      }
      
      return {
        'success': false,
        'message': 'Registration failed. Please try again.',
      };
    } on FirebaseAuthException catch (e) {
      String errorMessage = _getFirebaseErrorMessage(e.code);
      _errorMessage = errorMessage;
      return {
        'success': false,
        'message': errorMessage,
      };
    } catch (e) {
      String errorMessage = 'Registration failed: $e';
      _errorMessage = errorMessage;
      return {
        'success': false,
        'message': errorMessage,
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Sign in user
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await FirebaseService.signIn(
        email: email,
        password: password,
      );

      if (result != null) {
        // Save remember me preference
        SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setBool('remember_me', rememberMe);
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('userId', result['uid']);
        
        // Load user data
        await _loadUserData();
        
        // Check user status
        if (_currentUser?.status.toLowerCase() != 'verified' || 
            !(_currentUser?.isActive ?? false)) {
          await logout();
          return {
            'success': false,
            'message': 'Your account is not verified or has been deactivated. Please contact admin.',
          };
        }

        return {
          'success': true,
          'message': 'Login successful!',
          'user': _currentUser,
        };
      }
      
      return {
        'success': false,
        'message': 'Invalid credentials',
      };
    } on FirebaseAuthException catch (e) {
      String errorMessage = _getFirebaseErrorMessage(e.code);
      _errorMessage = errorMessage;
      return {
        'success': false,
        'message': errorMessage,
      };
    } catch (e) {
      String errorMessage = 'Login failed: $e';
      _errorMessage = errorMessage;
      return {
        'success': false,
        'message': errorMessage,
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Sign out user
  Future<Map<String, dynamic>> signOut() async {
    return await logout();
  }

  // Logout user
  Future<Map<String, dynamic>> logout() async {
    print('AuthProvider: logout started');
    _isLoading = true;
    notifyListeners();

    try {
      // Sign out from Firebase Auth
      await FirebaseService.signOut();
      print('AuthProvider: Firebase signOut completed');
      
      // Clear SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      print('AuthProvider: SharedPreferences cleared');
      
      // Clear all Hive boxes
      try {
        final userBox = await Hive.openBox('userBox');
        await userBox.clear();
        
        final visitBox = await Hive.openBox('visits');
        await visitBox.clear();
        
        final notificationBox = await Hive.openBox('notifications');
        await notificationBox.clear();
        
        final settingsBox = await Hive.openBox('settingsBox');
        await settingsBox.clear();
        
        print('AuthProvider: All Hive boxes cleared');
      } catch (e) {
        print('AuthProvider: Error clearing Hive boxes: $e');
      }

      // Cancel profile subscription
      _profileSubscription?.cancel();

      // Reset all state
      _firebaseUser = null;
      _currentUser = null;
      _userProfile = null;
      _isLoggedIn = false;
      _errorMessage = null;
      
      print('AuthProvider: User state reset, logout completed');
      
      return {
        'success': true,
        'message': 'Logged out successfully',
      };
    } catch (e) {
      print('AuthProvider: Error during logout: $e');
      _errorMessage = 'Failed to logout: $e';
      return {
        'success': false,
        'message': 'Failed to logout: $e',
      };
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update profile
  Future<Map<String, dynamic>> updateProfile({
    String? name,
    String? phone,
    String? address,
  }) async {
    if (_firebaseUser == null) {
      return {'success': false, 'error': 'User not authenticated'};
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      Map<String, dynamic> updates = {};
      
      if (name != null && name.isNotEmpty) updates['name'] = name;
      if (phone != null && phone.isNotEmpty) updates['phone'] = phone;
      if (address != null && address.isNotEmpty) updates['address'] = address;

      if (updates.isNotEmpty) {
        await FirebaseService.updateUserProfile(_firebaseUser!.uid, updates);
        return {'success': true, 'message': 'Profile updated successfully'};
      }
      
      return {'success': false, 'error': 'No updates provided'};
    } catch (e) {
      String errorMessage = 'Failed to update profile: $e';
      _errorMessage = errorMessage;
      return {'success': false, 'error': errorMessage};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Upload profile picture
  Future<Map<String, dynamic>> uploadProfilePicture(String filePath) async {
    if (_firebaseUser == null) {
      return {'success': false, 'error': 'User not authenticated'};
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? downloadUrl = await FirebaseService.uploadDocument(
        file: File(filePath),
        userId: _firebaseUser!.uid,
        documentType: 'profile_picture',
      );

      if (downloadUrl != null) {
        return {'success': true, 'message': 'Profile picture updated successfully'};
      } else {
        return {'success': false, 'error': 'Failed to upload profile picture'};
      }
    } catch (e) {
      String errorMessage = 'Failed to upload profile picture: $e';
      _errorMessage = errorMessage;
      return {'success': false, 'error': errorMessage};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Upload ID proof document
  Future<Map<String, dynamic>> uploadIdProof(String filePath) async {
    if (_firebaseUser == null) {
      return {'success': false, 'error': 'User not authenticated'};
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      String? downloadUrl = await FirebaseService.uploadDocument(
        file: File(filePath),
        userId: _firebaseUser!.uid,
        documentType: 'id_proof',
      );

      if (downloadUrl != null) {
        return {'success': true, 'message': 'ID proof uploaded successfully. Please wait for admin verification.'};
      } else {
        return {'success': false, 'error': 'Failed to upload ID proof'};
      }
    } catch (e) {
      String errorMessage = 'Failed to upload ID proof: $e';
      _errorMessage = errorMessage;
      return {'success': false, 'error': errorMessage};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Password reset
  Future<Map<String, dynamic>> resetPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await FirebaseService.resetPassword(email);
      return {'success': true, 'message': 'Password reset email sent'};
    } on FirebaseAuthException catch (e) {
      String errorMessage = _getFirebaseErrorMessage(e.code);
      _errorMessage = errorMessage;
      return {'success': false, 'error': errorMessage};
    } catch (e) {
      String errorMessage = 'Failed to send password reset email: $e';
      _errorMessage = errorMessage;
      return {'success': false, 'error': errorMessage};
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Send password reset email
  Future<bool> sendPasswordResetEmail(String email) async {
    final result = await resetPassword(email);
    return result['success'] ?? false;
  }

  // Update password
  Future<bool> updatePassword(String newPassword) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await FirebaseService.updatePassword(newPassword);
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update password: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Refresh user data
  Future<void> refreshUserData() async {
    if (_firebaseUser != null) {
      await _loadUserData();
      notifyListeners();
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Helper method to get Firebase error messages
  String _getFirebaseErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'weak-password':
        return 'Password is too weak';
      case 'email-already-in-use':
        return 'An account already exists with this email';
      case 'invalid-email':
        return 'Invalid email address';
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Wrong password';
      case 'user-disabled':
        return 'User account has been disabled';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection';
      default:
        return 'Authentication error occurred';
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

  @override
  void dispose() {
    _profileSubscription?.cancel();
    super.dispose();
  }
}
