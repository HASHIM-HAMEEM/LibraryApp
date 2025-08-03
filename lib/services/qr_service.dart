import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../services/firebase_service.dart';
import '../models/user_profile_model.dart';

class QRService {
  static const String _encryptionKey = 'your-secret-encryption-key'; // Use same key as web app
  
  // Generate QR code data for user
  static Future<Map<String, dynamic>?> generateQRCodeData(String userId) async {
    try {
      // Get user profile
      UserProfile? userProfile = await FirebaseService.getUserProfile(userId);
      if (userProfile == null) {
        throw Exception('User profile not found');
      }

      // Check if user is verified and has active subscription
      if (!userProfile.isVerified) {
        throw Exception('User account is not verified');
      }

      if (!userProfile.isSubscriptionActive) {
        throw Exception('No active subscription found');
      }

      // Create QR data matching web app structure
      final qrData = {
        'userId': userProfile.id,
        'fullName': userProfile.name,
        'email': userProfile.email,
        'subscriptionValidUntil': userProfile.subscriptionEnd?.toIso8601String() ?? '',
        'role': userProfile.role,
        'institutionId': 'iqralibrary2025', // Match your Firebase project ID
        'profilePicUrl': userProfile.profilePictureUrl,
        'generatedAt': DateTime.now().toIso8601String(),
      };

      // Encrypt the data
      String encryptedData = _encryptData(jsonEncode(qrData));
      
      // Generate hash for verification
      String dataHash = _generateHash(encryptedData);

      // Create final QR payload
      final qrPayload = {
        'data': encryptedData,
        'hash': dataHash,
        'version': '1.0',
      };

      // Update user profile with QR data
      await FirebaseService.updateUserProfile(userId, {
        'qr_data': encryptedData,
        'last_qr_generated_at': DateTime.now().toIso8601String(),
      });

      return {
        'success': true,
        'qrData': jsonEncode(qrPayload),
        'displayData': qrData,
        'expiresAt': DateTime.now().add(Duration(minutes: 5)).toIso8601String(),
      };
    } catch (e) {
      print('Error generating QR code: $e');
      return {
        'success': false,
        'error': e.toString(),
      };
    }
  }

  // Validate QR code (for scanning)
  static Future<Map<String, dynamic>> validateQRCode(String qrCodeData) async {
    try {
      // Parse QR payload
      final qrPayload = jsonDecode(qrCodeData);
      
      if (qrPayload['data'] == null || qrPayload['hash'] == null) {
        throw Exception('Invalid QR code format');
      }

      String encryptedData = qrPayload['data'];
      String providedHash = qrPayload['hash'];

      // Verify hash
      String calculatedHash = _generateHash(encryptedData);
      if (calculatedHash != providedHash) {
        throw Exception('QR code verification failed');
      }

      // Decrypt data
      String decryptedData = _decryptData(encryptedData);
      final userData = jsonDecode(decryptedData);

      // Check QR code expiry (5 minutes)
      DateTime generatedAt = DateTime.parse(userData['generatedAt']);
      if (DateTime.now().difference(generatedAt).inMinutes > 5) {
        throw Exception('QR code has expired');
      }

      // Validate user in database
      UserProfile? userProfile = await FirebaseService.getUserProfile(userData['userId']);
      if (userProfile == null) {
        throw Exception('User not found');
      }

      // Check user status and subscription
      if (!userProfile.isVerified) {
        throw Exception('User account is not verified');
      }

      if (!userProfile.isSubscriptionActive) {
        throw Exception('User subscription has expired');
      }

      return {
        'success': true,
        'isValid': true,
        'userData': userProfile,
        'scanData': userData,
      };
    } catch (e) {
      print('Error validating QR code: $e');
      return {
        'success': false,
        'isValid': false,
        'error': e.toString(),
      };
    }
  }

  // Log scan entry/exit
  static Future<void> logScanEntry({
    required String userId,
    required String scanType, // 'entry' or 'exit'
    String location = 'Main Library',
  }) async {
    try {
      await FirebaseService.logVisit(
        userId: userId,
        visitType: scanType,
        scannedBy: 'QR Scanner',
      );
    } catch (e) {
      print('Error logging scan: $e');
    }
  }

  // Check if user can generate QR code
  static Future<Map<String, dynamic>> canGenerateQR(String userId) async {
    try {
      UserProfile? userProfile = await FirebaseService.getUserProfile(userId);
      if (userProfile == null) {
        return {
          'canGenerate': false,
          'reason': 'User profile not found',
        };
      }

      if (!userProfile.isVerified) {
        return {
          'canGenerate': false,
          'reason': 'Account pending verification',
          'status': userProfile.status,
        };
      }

      if (!userProfile.isSubscriptionActive) {
        return {
          'canGenerate': false,
          'reason': 'No active subscription',
          'subscriptionStatus': userProfile.subscriptionStatus,
          'subscriptionEnd': userProfile.subscriptionEnd?.toIso8601String(),
        };
      }

      return {
        'canGenerate': true,
        'userProfile': userProfile,
      };
    } catch (e) {
      return {
        'canGenerate': false,
        'reason': 'Error checking user status: $e',
      };
    }
  }

  // Refresh QR code
  static Future<Map<String, dynamic>?> refreshQRCode(String userId) async {
    // Same as generateQRCodeData but with explicit refresh
    return await generateQRCodeData(userId);
  }

  // Private helper methods for encryption/decryption
  static String _encryptData(String data) {
    // Simple base64 encoding for demo - use proper encryption in production
    // Match the encryption method used in web app
    var bytes = utf8.encode(data + _encryptionKey);
    return base64.encode(bytes);
  }

  static String _decryptData(String encryptedData) {
    // Simple base64 decoding for demo - use proper decryption in production
    // Match the decryption method used in web app
    try {
      var bytes = base64.decode(encryptedData);
      String decoded = utf8.decode(bytes);
      return decoded.replaceAll(_encryptionKey, '');
    } catch (e) {
      throw Exception('Failed to decrypt QR data');
    }
  }

  static String _generateHash(String data) {
    var bytes = utf8.encode(data + _encryptionKey);
    var digest = sha256.convert(bytes);
    return digest.toString();
  }

  // Get QR code display info
  static Map<String, dynamic> getQRDisplayInfo(UserProfile userProfile) {
    return {
      'name': userProfile.name,
      'email': userProfile.email,
      'subscriptionType': userProfile.subscriptionType ?? 'N/A',
      'subscriptionEnd': userProfile.subscriptionEnd?.toIso8601String() ?? 'N/A',
      'status': userProfile.status,
      'role': userProfile.role,
      'isActive': userProfile.isSubscriptionActive,
      'isExpiring': userProfile.isSubscriptionExpiring,
    };
  }
}
