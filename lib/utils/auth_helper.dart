import 'package:shared_preferences/shared_preferences.dart';

/// Helper class for managing authentication state
class AuthHelper {
  static const String _keyStaySignedIn = 'stay_signed_in';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserPassword = 'user_password';

  /// Save login credentials if stay signed in is enabled
  static Future<void> saveLoginCredentials({
    required String email,
    required String password,
    required bool staySignedIn,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (staySignedIn) {
      await prefs.setBool(_keyStaySignedIn, true);
      await prefs.setString(_keyUserEmail, email);
      await prefs.setString(_keyUserPassword, password);
    } else {
      await clearLoginCredentials();
    }
  }

  /// Get saved login credentials if stay signed in was enabled
  static Future<Map<String, String>?> getSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final staySignedIn = prefs.getBool(_keyStaySignedIn) ?? false;
    
    if (staySignedIn) {
      final email = prefs.getString(_keyUserEmail);
      final password = prefs.getString(_keyUserPassword);
      
      if (email != null && password != null) {
        return {'email': email, 'password': password};
      }
    }
    
    return null;
  }

  /// Clear saved login credentials
  static Future<void> clearLoginCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyStaySignedIn);
    await prefs.remove(_keyUserEmail);
    await prefs.remove(_keyUserPassword);
  }

  /// Check if user is currently signed in
  static Future<bool> isSignedIn() async {
    final credentials = await getSavedCredentials();
    return credentials != null;
  }
}

