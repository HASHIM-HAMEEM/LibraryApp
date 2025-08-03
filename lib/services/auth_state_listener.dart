import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../providers/auth_provider.dart' as auth_provider;
import 'package:provider/provider.dart';
import 'package:flutter/material.dart';

class AuthStateListener {
  static bool _initialized = false;
  static StreamSubscription<firebase_auth.User?>? _subscription;
  
  static void startListening(BuildContext context) {
    if (_initialized) return;
    _initialized = true;
    // Listen to Firebase auth state changes
    _subscription = firebase_auth.FirebaseAuth.instance.authStateChanges().listen((firebase_auth.User? user) async {
      if (user == null) {
        print('AuthStateListener: User is signed out');
        return;
      }
      
      print('AuthStateListener: User is signed in: ${user.uid}');
      
      // The auth provider automatically loads user profile when auth state changes
      // We just need to check the user status from the profile
      final authProvider = Provider.of<auth_provider.AuthProvider>(context, listen: false);
      
      // Wait a bit for the profile to load
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Check user status
      if (authProvider.userProfile?.status.toLowerCase() != 'verified' || 
          !(authProvider.userProfile?.isActive ?? false)) {
        // Sign out if user is not verified or not active
        await authProvider.signOut();
      }
    });
  }
  
  static void stopListening() {
    _subscription?.cancel();
  }
}
