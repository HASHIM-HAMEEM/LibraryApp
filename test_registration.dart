import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  // Test Firebase Auth registration
  print('Testing Firebase Auth registration...');
  
  try {
    // Initialize Firebase (this should already be done in main.dart)
    // For testing purposes, we'll just use the existing instance
    
    final auth = FirebaseAuth.instance;
    final db = FirebaseFirestore.instance;
    
    // Test creating a user
    print('Creating test user...');
    final UserCredential userCredential = await auth.createUserWithEmailAndPassword(
      email: 'testuser@example.com',
      password: 'password123',
    );
    
    print('User created successfully: ${userCredential.user?.uid}');
    
    // Test creating user profile in Firestore
    final uid = userCredential.user?.uid;
    if (uid != null) {
      print('Creating user profile in Firestore...');
      await db.collection('user_profiles').doc(uid).set({
        'name': 'Test User',
        'email': 'testuser@example.com',
        'phone': '1234567890',
        'role': 'student',
        'status': 'pending',
        'is_active': false,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });
      
      print('User profile created successfully');
    }
    
    // Test signing out
    print('Signing out...');
    await auth.signOut();
    print('Signed out successfully');
    
  } catch (e) {
    print('Error during registration test: $e');
  }
}
