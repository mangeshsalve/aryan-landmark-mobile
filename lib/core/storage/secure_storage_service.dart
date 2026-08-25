import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Centralized secure storage for authentication state.
///
/// Backed by Keychain on iOS and EncryptedSharedPreferences on Android.
/// This is the ONLY approved place to persist the access token — never
/// SharedPreferences, plain files, or logs (CLAUDE.md section 6).
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  static const _accessTokenKey = 'auth_access_token';
  static const _userJsonKey = 'auth_user_json';

  Future<void> saveSession({required String accessToken, required String userJson}) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    await _storage.write(key: _userJsonKey, value: userJson);
  }

  Future<String?> readAccessToken() => _storage.read(key: _accessTokenKey);

  Future<String?> readUserJson() => _storage.read(key: _userJsonKey);

  Future<void> clearSession() async {
    await _storage.delete(key: _accessTokenKey);
    await _storage.delete(key: _userJsonKey);
  }
}
