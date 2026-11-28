import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/session.dart';
import '../services/session_storage.dart';
import 'app_providers.dart';

/// Loaded once in main() before runApp, then injected via an override.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
      'sharedPreferencesProvider must be overridden in main()'),
);

final sessionStorageProvider = Provider<SessionStorage>(
  (ref) => SessionStorage(ref.watch(sharedPreferencesProvider)),
);

@immutable
class AuthState {
  final Session? session;

  /// True when the last logout was forced by a 401 from the server.
  final bool sessionExpired;

  const AuthState({this.session, this.sessionExpired = false});

  bool get isLoggedIn => session != null;
}

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() => AuthState(session: ref.watch(sessionStorageProvider).read());

  Future<void> login({required String email, required String password}) async {
    final session = await ref
        .read(apiServiceProvider)
        .login(email: email, password: password);
    await _start(session);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final session = await ref
        .read(apiServiceProvider)
        .register(name: name, email: email, password: password);
    await _start(session);
  }

  Future<void> logout() async {
    await ref.read(sessionStorageProvider).clear();
    state = const AuthState();
  }

  /// Called by [AuthInterceptor] when the server answers 401.
  ///
  /// Only acts if [rejectedToken] is still the current token, so a late 401
  /// from an old session cannot log out a user who has since logged in again.
  /// Several parallel 401s end the session once.
  Future<void> expireSession(String rejectedToken) async {
    if (state.session?.token != rejectedToken) return;
    state = const AuthState(sessionExpired: true);
    await ref.read(sessionStorageProvider).clear();
  }

  Future<void> _start(Session session) async {
    await ref.read(sessionStorageProvider).write(session);
    state = AuthState(session: session);
  }
}

final authProvider =
    NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

/// Current bearer token (null when logged out). Data providers watch this so
/// they refetch, and drop the previous user's data, whenever the user changes.
final authTokenProvider = Provider<String?>(
  (ref) => ref.watch(authProvider.select((s) => s.session?.token)),
);
