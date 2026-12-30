import 'package:shared_preferences/shared_preferences.dart';

class SessionStorage {
  static const _userIdKey = 'user_id';
  final SharedPreferences _prefs;

  SessionStorage(this._prefs);

  String? get userId => _prefs.getString(_userIdKey);

  Future<void> setUserId(String userId) => _prefs.setString(_userIdKey, userId);

  Future<void> clearSession() => _prefs.remove(_userIdKey);
}
