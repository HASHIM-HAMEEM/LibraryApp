import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../models/user_profile_model.dart';

class FirebaseService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  // Collection references
  static CollectionReference get _userProfiles => _db.collection('user_profiles');
  static CollectionReference get _attendanceLogs => _db.collection('attendance_logs');
  static CollectionReference get _notifications => _db.collection('notifications');
  static CollectionReference get _subscriptions => _db.collection('subscriptions');

  // Utility methods
  static String? getCurrentUserId() {
    try {
      return _auth.currentUser?.uid;
    } catch (e) {
      print('Error getting current user ID: $e');
      return null;
    }
  }

  static bool isUserLoggedIn() {
    try {
      return _auth.currentUser != null;
    } catch (e) {
      print('Error checking login status: $e');
      return false;
    }
  }

  // Authentication Methods
  static Future<Map<String, dynamic>?> signUp({
    required String email,
    required String password,
    required String name,
    String? phone,
  }) async {
    try {
      final UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (userCredential.user != null) {
        // Create user profile in Firestore
        await createUserProfile(
          uid: userCredential.user!.uid,
          name: name,
          email: email,
          phone: phone,
        );
        
        return {
          'uid': userCredential.user!.uid,
          'email': email,
          'name': name,
          'phone': phone,
        };
      }
      return null;
    } catch (e) {
      print('Error in signUp: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      if (userCredential.user != null) {
        // Update last login timestamp
        await updateUserProfile(userCredential.user!.uid, {
          'last_login': FieldValue.serverTimestamp(),
        });
        
        return {
          'uid': userCredential.user!.uid,
          'email': email,
        };
      }
      return null;
    } catch (e) {
      print('Error in signIn: $e');
      return null;
    }
  }

  static Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print('Error in signOut: $e');
    }
  }

  static Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      print('Error in resetPassword: $e');
      rethrow;
    }
  }

  static Future<void> updatePassword(String newPassword) async {
    try {
      final User? user = _auth.currentUser;
      if (user != null) {
        await user.updatePassword(newPassword);
      }
    } catch (e) {
      print('Error in updatePassword: $e');
      rethrow;
    }
  }

  // User Profile Management
  static Future<void> createUserProfile({
    required String uid,
    required String name,
    required String email,
    String? phone,
    String role = 'student',
    String status = 'pending',
    bool isActive = false,
  }) async {
    try {
      final userProfile = UserProfile(
        id: uid,
        email: email,
        name: name,
        phone: phone,
        role: role,
        status: status,
        subscriptionStatus: 'inactive',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isActive: isActive,
      );

      await _userProfiles.doc(uid).set(userProfile.toFirestore());
    } catch (e) {
      print('Error creating user profile: $e');
      rethrow;
    }
  }

  static Future<UserProfile?> getUserProfile(String uid) async {
    try {
      print('FirebaseService: Getting user profile for UID: $uid');
      final doc = await _userProfiles.doc(uid).get();
      print('FirebaseService: Document exists: ${doc.exists}');
      
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        print('FirebaseService: User profile data: $data');
        return UserProfile.fromFirestore(data, doc.id);
      }
      
      print('FirebaseService: No user profile found for UID: $uid');
      return null;
    } catch (e) {
      print('FirebaseService: Error getting user profile: $e');
      throw Exception('Failed to get user profile: $e');
    }
  }

  static Future<Map<String, dynamic>?> getUserProfileData(String uid) async {
    try {
      print('FirebaseService: Getting user profile data for UID: $uid');
      final doc = await _userProfiles.doc(uid).get();
      print('FirebaseService: Document exists: ${doc.exists}');
      
      if (doc.exists) {
        final data = doc.data() as Map<String, dynamic>;
        print('FirebaseService: User profile data: $data');
        return data;
      }
      
      print('FirebaseService: No user profile found for UID: $uid');
      return null;
    } catch (e) {
      print('FirebaseService: Error getting user profile: $e');
      throw Exception('Failed to get user profile: $e');
    }
  }

  static Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    try {
      await _userProfiles.doc(uid).update({
        ...data,
        'updated_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating user profile: $e');
      rethrow;
    }
  }

  // Document Upload Methods
  static Future<String?> uploadDocument({
    required File file,
    required String userId,
    required String documentType, // 'profile_picture' or 'id_proof'
  }) async {
    try {
      String fileName = '${userId}_${documentType}_${DateTime.now().millisecondsSinceEpoch}';
      Reference ref = _storage.ref().child('documents/$documentType/$fileName');
      
      UploadTask uploadTask = ref.putFile(file);
      TaskSnapshot snapshot = await uploadTask;
      
      String downloadUrl = await snapshot.ref.getDownloadURL();
      
      // Update user profile with document URL
      String fieldName = documentType == 'profile_picture' 
          ? 'profile_picture_url' 
          : 'id_proof_url';
      
      await updateUserProfile(userId, {fieldName: downloadUrl});
      
      return downloadUrl;
    } catch (e) {
      print('Error uploading document: $e');
      return null;
    }
  }

  // Admin Functions
  static Future<void> approveUser(String userId, String adminId) async {
    try {
      await updateUserProfile(userId, {
        'status': 'verified',
        'is_active': true,
        'approved_by': adminId,
        'approved_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error approving user: $e');
      rethrow;
    }
  }

  static Future<void> rejectUser(String userId, String reason, String adminId) async {
    try {
      await updateUserProfile(userId, {
        'status': 'rejected',
        'is_active': false,
        'rejection_reason': reason,
        'rejected_by': adminId,
        'rejected_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error rejecting user: $e');
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> getPendingUsers() async {
    try {
      final querySnapshot = await _userProfiles
          .where('status', isEqualTo: 'pending')
          .get();
      
      return querySnapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data() as Map<String, dynamic>,
      }).toList();
    } catch (e) {
      print('Error getting pending users: $e');
      rethrow;
    }
  }

  // QR Code Management
  static Future<String> generateQRToken(String userId) async {
    try {
      final token = 'qr_${DateTime.now().millisecondsSinceEpoch}_$userId';
      final expiryTime = DateTime.now().add(const Duration(minutes: 5));
      
      await updateUserProfile(userId, {
        'qr_token': token,
        'qr_token_expires_at': Timestamp.fromDate(expiryTime),
      });
      
      return token;
    } catch (e) {
      print('Error generating QR token: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>?> validateQRToken(String token) async {
    try {
      final querySnapshot = await _userProfiles
          .where('qr_token', isEqualTo: token)
          .limit(1)
          .get();
      
      if (querySnapshot.docs.isEmpty) {
        return null;
      }
      
      final doc = querySnapshot.docs.first;
      final data = doc.data() as Map<String, dynamic>;
      final expiryTime = (data['qr_token_expires_at'] as Timestamp?)?.toDate();
      
      if (expiryTime == null || DateTime.now().isAfter(expiryTime)) {
        return null;
      }
      
      return {
        'id': doc.id,
        ...data,
      };
    } catch (e) {
      print('Error validating QR token: $e');
      rethrow;
    }
  }

  // Visit/Attendance Management
  static Future<void> logVisit({
    required String userId,
    required String visitType, // 'entry' or 'exit'
    String? scannedBy,
  }) async {
    try {
      await _attendanceLogs.add({
        'user_id': userId,
        'visit_type': visitType,
        'timestamp': FieldValue.serverTimestamp(),
        'scanned_by': scannedBy,
      });
    } catch (e) {
      print('Error logging visit: $e');
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> getUserVisits(String userId) async {
    try {
      final querySnapshot = await _attendanceLogs
          .where('user_id', isEqualTo: userId)
          .get();
      
      final visits = querySnapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data() as Map<String, dynamic>,
      }).toList();
      
      // Sort by timestamp in the app to avoid Firestore index requirement
      visits.sort((a, b) {
        final timestampA = a['timestamp'];
        final timestampB = b['timestamp'];
        
        if (timestampA is Timestamp && timestampB is Timestamp) {
          return timestampB.compareTo(timestampA); // Descending order
        }
        return 0;
      });
      
      return visits;
    } catch (e) {
      print('Error getting user visits: $e');
      rethrow;
    }
  }

  // Notification Management
  static Future<void> sendNotification({
    required String userId,
    required String title,
    required String message,
    String type = 'info',
  }) async {
    try {
      await _notifications.add({
        'user_id': userId,
        'title': title,
        'message': message,
        'type': type,
        'is_read': false,
        'created_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error sending notification: $e');
      rethrow;
    }
  }

  static Future<List<Map<String, dynamic>>> getUserNotifications(String userId) async {
    try {
      final querySnapshot = await _notifications
          .where('user_id', isEqualTo: userId)
          .orderBy('created_at', descending: true)
          .get();
      
      return querySnapshot.docs.map((doc) => {
        'id': doc.id,
        ...doc.data() as Map<String, dynamic>,
      }).toList();
    } catch (e) {
      print('Error getting user notifications: $e');
      rethrow;
    }
  }

  // Subscription Management
  static Future<void> updateSubscription({
    required String userId,
    required String planType,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      await updateUserProfile(userId, {
        'subscription_status': 'active',
        'subscription_type': planType,
        'subscription_start': startDate.toIso8601String(),
        'subscription_end': endDate.toIso8601String(),
      });

      // Also create subscription record
      await _subscriptions.add({
        'user_id': userId,
        'plan_type': planType,
        'start_date': startDate.toIso8601String(),
        'end_date': endDate.toIso8601String(),
        'status': 'active',
        'payment_status': 'completed',
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating subscription: $e');
      rethrow;
    }
  }

  // Real-time Streams
  static Stream<DocumentSnapshot> getUserProfileStream(String uid) {
    return _userProfiles.doc(uid).snapshots();
  }

  static Stream<QuerySnapshot> getUserNotificationsStream(String userId) {
    return _notifications
        .where('user_id', isEqualTo: userId)
        .orderBy('created_at', descending: true)
        .snapshots();
  }

  static Stream<UserProfile?> getUserProfileModelStream(String userId) {
    return _userProfiles.doc(userId).snapshots().map((doc) {
      if (doc.exists) {
        return UserProfile.fromFirestore(
          doc.data() as Map<String, dynamic>,
          doc.id,
        );
      }
      return null;
    });
  }
}
