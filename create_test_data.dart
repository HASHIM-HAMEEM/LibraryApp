import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

// Import your Firebase configuration
import 'lib/firebase_options.dart';

Future<void> main() async {
  // Initialize Firebase
  await Firebase.initializeApp(
    options: firebaseOptions,
  );
  
  final db = FirebaseFirestore.instance;
  
  try {
    // Create test admin user
    await db.collection('user_profiles').doc('admin_001').set({
      'email': 'admin@iqralibrary.com',
      'name': 'Library Admin',
      'phone': '+1234567890',
      'role': 'admin',
      'status': 'verified',
      'is_active': true,
      'profile_picture_url': null,
      'subscription_status': 'active',
      'subscription_type': 'monthly',
      'subscription_start': FieldValue.serverTimestamp(),
      'subscription_end': FieldValue.serverTimestamp(),
      'qr_token': null,
      'qr_token_expires_at': null,
      'last_qr_generated_at': null,
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    });
    
    print('Admin user created successfully');
    
    // Create test student user
    await db.collection('user_profiles').doc('student_001').set({
      'email': 'student@iqralibrary.com',
      'name': 'Test Student',
      'phone': '+1987654321',
      'role': 'student',
      'status': 'verified',
      'is_active': true,
      'profile_picture_url': null,
      'subscription_status': 'active',
      'subscription_type': 'weekly',
      'subscription_start': FieldValue.serverTimestamp(),
      'subscription_end': FieldValue.serverTimestamp(),
      'qr_token': 'qr_1234567890_student_001',
      'qr_token_expires_at': FieldValue.serverTimestamp(),
      'last_qr_generated_at': FieldValue.serverTimestamp(),
      'created_at': FieldValue.serverTimestamp(),
      'updated_at': FieldValue.serverTimestamp(),
    });
    
    print('Student user created successfully');
    
    // Create sample attendance logs
    await db.collection('attendance_logs').add({
      'user_id': 'student_001',
      'visit_type': 'entry',
      'timestamp': FieldValue.serverTimestamp(),
      'scanned_by': 'admin_001',
    });
    
    await db.collection('attendance_logs').add({
      'user_id': 'student_001',
      'visit_type': 'exit',
      'timestamp': FieldValue.serverTimestamp(),
      'scanned_by': 'admin_001',
    });
    
    print('Attendance logs created successfully');
    
    // Create sample notifications
    await db.collection('notifications').add({
      'user_id': 'student_001',
      'title': 'Welcome to Iqra Library',
      'message': 'Your account has been approved. You can now access all library services.',
      'type': 'info',
      'is_read': false,
      'created_at': FieldValue.serverTimestamp(),
    });
    
    await db.collection('notifications').add({
      'user_id': 'student_001',
      'title': 'Subscription Expiring Soon',
      'message': 'Your weekly subscription will expire in 2 days. Please renew to continue accessing library services.',
      'type': 'warning',
      'is_read': false,
      'created_at': FieldValue.serverTimestamp(),
    });
    
    print('Notifications created successfully');
    print('All test data has been created in Firebase!');
  } catch (e) {
    print('Error creating test data: $e');
  }
}
