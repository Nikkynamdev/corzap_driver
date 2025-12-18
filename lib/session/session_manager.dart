import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {
  // 🔑 Keys
  static const _keyToken = 'token';
  static const _keyIsLoggedIn = 'is_logged_in';
  static const _keyDriverId = 'driver_id';
  static const _keyFcmToken = 'fcm_token';
  static const _keyOnDuty = 'driver_on_duty';
  static const _keyVehicleType = 'vehicle_type';

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  // 🔹 In-memory cache
  static String? _cachedToken;
  static String? _cachedDriverId;
  static String? _cachedFcmToken;
  static String? _cachedVehicleType;
  static bool _cachedOnDuty = false;

  /// ✅ Save login session
  static Future<void> saveSession({
    required String token,
    required String driverId,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyDriverId, driverId);

    // Secure storage for token
    await _secureStorage.write(key: _keyToken, value: token);

    _cachedToken = token;
    _cachedDriverId = driverId;
  }

  /// ✅ Save FCM token
  static Future<void> saveFcmToken(String fcmToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyFcmToken, fcmToken);
    _cachedFcmToken = fcmToken;
  }

  /// ✅ Save duty status (ONLINE/OFFLINE)
  static Future<void> setDriverStatus(bool isOnline) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnDuty, isOnline);
    _cachedOnDuty = isOnline;
  }

  /// ✅ Get duty status (ONLINE/OFFLINE)
  static Future<bool> getDriverStatus() async {
    final prefs = await SharedPreferences.getInstance();
    _cachedOnDuty = prefs.getBool(_keyOnDuty) ?? false;
    return _cachedOnDuty;
  }

  /// ✅ Save vehicle type (bike/car/auto)
  static Future<void> saveVehicleType(String type) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyVehicleType, type);
    _cachedVehicleType = type;
  }

  /// ✅ Load all session data at app start
  static Future<void> initSession() async {
    final prefs = await SharedPreferences.getInstance();

    _cachedToken = await _secureStorage.read(key: _keyToken);
    _cachedDriverId = prefs.getString(_keyDriverId);
    _cachedFcmToken = prefs.getString(_keyFcmToken);
    _cachedVehicleType = prefs.getString(_keyVehicleType);
    _cachedOnDuty = prefs.getBool(_keyOnDuty) ?? false;
  }

  /// 🔹 Getters (FAST – no async)
  static String? getToken() => _cachedToken;
  static String? getDriverId() => _cachedDriverId;
  static String? getFcmToken() => _cachedFcmToken;
  static String? getVehicleType() => _cachedVehicleType;
  static bool isOnDuty() => _cachedOnDuty;

  /// ✅ Login check
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  /// 🧹 Clear session (Logout)
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    await _secureStorage.deleteAll();

    _cachedToken = null;
    _cachedDriverId = null;
    _cachedFcmToken = null;
    _cachedVehicleType = null;
    _cachedOnDuty = false;
  }
}
