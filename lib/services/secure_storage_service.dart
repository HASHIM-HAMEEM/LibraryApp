import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static final _storage = FlutterSecureStorage(
    aOptions: const AndroidOptions(encryptedSharedPreferences: true),
    iOptions: const IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  // Keys
  static const String _authTokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userIdKey = 'user_id';
  static const String _qrTokenKey = 'qr_token';
  static const String _lastLoginKey = 'last_login';
  static const String _loginAttemptsKey = 'login_attempts';

  // Auth tokens
  static Future<void> saveAuthToken(String token) async {
    await _storage.write(key: _authTokenKey, value: token);
  }

  static Future<String?> getAuthToken() async {
    return await _storage.read(key: _authTokenKey);
  }

  static Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: _refreshTokenKey, value: token);
  }

  static Future<String?> getRefreshToken() async {
    return await _storage.read(key: _refreshTokenKey);
  }

  static Future<void> saveUserId(String userId) async {
    await _storage.write(key: _userIdKey, value: userId);
  }

  static Future<String?> getUserId() async {
    return await _storage.read(key: _userIdKey);
  }

  // QR Token
  static Future<void> saveQrToken(String token) async {
    await _storage.write(key: _qrTokenKey, value: token);
  }

  static Future<String?> getQrToken() async {
    return await _storage.read(key: _qrTokenKey);
  }

  // Login tracking for rate limiting
  static Future<void> saveLastLogin() async {
    await _storage.write(
      key: _lastLoginKey, 
      value: DateTime.now().toIso8601String(),
    );
  }

  static Future<DateTime?> getLastLogin() async {
    final dateString = await _storage.read(key: _lastLoginKey);
    if (dateString == null) return null;
    return DateTime.parse(dateString);
  }

  static Future<void> incrementLoginAttempts() async {
    final attempts = await getLoginAttempts();
    await _storage.write(
      key: _loginAttemptsKey, 
      value: (attempts + 1).toString(),
    );
  }

  static Future<int> getLoginAttempts() async {
    final attemptsString = await _storage.read(key: _loginAttemptsKey);
    return attemptsString != null ? int.parse(attemptsString) : 0;
  }

  static Future<void> resetLoginAttempts() async {
    await _storage.delete(key: _loginAttemptsKey);
  }

  // Clear all secure data
  static Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  // Check if user is locked out (rate limiting)
  static Future<bool> isLockedOut() async {
    final attempts = await getLoginAttempts();
    final lastLogin = await getLastLogin();
    
    // If 5 or more attempts and last attempt was within 15 minutes
    if (attempts >= 5 && lastLogin != null) {
      final fifteenMinutesAgo = DateTime.now().subtract(const Duration(minutes: 15));
      return lastLogin.isAfter(fifteenMinutesAgo);
    }
    
    return false;
  }
}
