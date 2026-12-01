import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String _emailKey = 'saved_email';
  static const String _passwordKey = 'saved_password';
  static const String _nameKey = 'saved_name';
  static const String _phoneKey = 'saved_phone';
  static const String _avatarIndexKey = 'saved_avatar_index';
  static const String _avatarImageKey = 'saved_avatar_image';
  static const String _isLoggedInKey = 'is_logged_in_v2'; // ← غيرنا الاسم عشان نتأكد

  static Future<void> saveCredentials({
    required String email,
    required String password,
    String? name,
    String? phone,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_emailKey, email);
    await prefs.setString(_passwordKey, password);
    if (name != null) await prefs.setString(_nameKey, name);
    if (phone != null) await prefs.setString(_phoneKey, phone);
    await prefs.setBool(_isLoggedInKey, true);

    print('✅ Credentials saved: $email');
    print('✅ isLoggedIn set to: true');
  }

  static Future<Map<String, String?>> getSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'email': prefs.getString(_emailKey),
      'password': prefs.getString(_passwordKey),
      'name': prefs.getString(_nameKey),
      'phone': prefs.getString(_phoneKey),
    };
  }

  static Future<int> getAvatarIndex() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_avatarIndexKey) ?? 0;
  }

  static Future<void> setAvatarIndex(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_avatarIndexKey, index);
    await prefs.remove(_avatarImageKey);
  }

  static Future<String?> getAvatarImage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_avatarImageKey);
  }

  static Future<void> setAvatarImage(String imagePath) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_avatarImageKey, imagePath);
  }

  static Future<void> updateProfile({
    String? name,
    String? phone,
    String? email,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (name != null) await prefs.setString(_nameKey, name);
    if (phone != null) await prefs.setString(_phoneKey, phone);
    if (email != null) await prefs.setString(_emailKey, email);
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getBool(_isLoggedInKey) ?? false;
    print('🔍 isLoggedIn check: $value');
    return value;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_isLoggedInKey, false);
    print('🚪 Logged out');
  }

  static Future<void> deleteAccount() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    print('🗑️ Account deleted');
  }
}