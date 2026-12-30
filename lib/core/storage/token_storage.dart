import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  final FlutterSecureStorage _storage;
  static const _accessTokenKey = 'access_token';
  String? _cachedToken;

  TokenStorage(this._storage);

  Future<void> init() async {
    _cachedToken = await _storage.read(key: _accessTokenKey);
  }

  Future<void> saveToken({required String accessToken}) async {
    _cachedToken = accessToken;
    await _storage.write(key: _accessTokenKey, value: accessToken);
  }

  String? get getAccessToken => _cachedToken;

  Future<void> clearTokens() async {
    _cachedToken = null;
    await _storage.delete(key: _accessTokenKey);
  }
}
