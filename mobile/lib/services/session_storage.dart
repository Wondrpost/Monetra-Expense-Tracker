import 'package:shared_preferences/shared_preferences.dart';

import '../models/session.dart';

/// Persists the session in SharedPreferences under `access_token`,
/// `user_name` and `user_email`.
///
/// Note: SharedPreferences is not encrypted. Fine for this local demo; a
/// production app should keep the token in flutter_secure_storage instead.
class SessionStorage {
  static const tokenKey = 'access_token';
  static const nameKey = 'user_name';
  static const emailKey = 'user_email';

  final SharedPreferences _prefs;

  SessionStorage(this._prefs);

  Session? read() {
    final token = _prefs.getString(tokenKey);
    if (token == null || token.isEmpty) return null;
    return Session(
      token: token,
      name: _prefs.getString(nameKey) ?? '',
      email: _prefs.getString(emailKey) ?? '',
    );
  }

  Future<void> write(Session session) async {
    await Future.wait([
      _prefs.setString(tokenKey, session.token),
      _prefs.setString(nameKey, session.name),
      _prefs.setString(emailKey, session.email),
    ]);
  }

  Future<void> clear() async {
    await Future.wait([
      _prefs.remove(tokenKey),
      _prefs.remove(nameKey),
      _prefs.remove(emailKey),
    ]);
  }
}
