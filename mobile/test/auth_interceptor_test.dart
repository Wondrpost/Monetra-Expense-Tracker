import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:expense_tracker/providers/app_providers.dart';
import 'package:expense_tracker/providers/auth_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers every request with [statusCode] and [body], and records requests.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.statusCode, [this.body = '{"detail":"x"}']);

  final int statusCode;
  final String body;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      body,
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late SharedPreferences prefs;
  late ProviderContainer container;
  late _FakeAdapter adapter;

  Future<void> setUpWith(int statusCode) async {
    SharedPreferences.setMockInitialValues({
      'access_token': 'tok-1',
      'user_name': 'Nikolas',
      'user_email': 'nikolas@example.com',
    });
    prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    adapter = _FakeAdapter(statusCode);
    container.read(dioProvider).httpClientAdapter = adapter;
  }

  test('stored session is loaded on startup', () async {
    await setUpWith(200);
    final session = container.read(authProvider).session;
    expect(session?.token, 'tok-1');
    expect(session?.name, 'Nikolas');
    expect(session?.email, 'nikolas@example.com');
  });

  test('protected requests carry the Bearer token', () async {
    await setUpWith(401);
    await expectLater(
      container.read(apiServiceProvider).getBudget(),
      throwsA(isA<DioException>()),
    );
    expect(adapter.requests.single.headers['Authorization'], 'Bearer tok-1');
  });

  test('401 on a protected request ends the session and clears storage',
      () async {
    await setUpWith(401);
    await expectLater(
      container.read(apiServiceProvider).getTransactions(),
      throwsA(isA<DioException>()),
    );
    await Future<void>.delayed(Duration.zero);

    final state = container.read(authProvider);
    expect(state.session, isNull);
    expect(state.sessionExpired, isTrue);
    expect(prefs.getString('access_token'), isNull);
    expect(prefs.getString('user_name'), isNull);
    expect(prefs.getString('user_email'), isNull);
  });

  test('401 from /auth/login is a wrong password, not an expired session',
      () async {
    await setUpWith(401);
    await expectLater(
      container
          .read(apiServiceProvider)
          .login(email: 'a@example.com', password: 'salah123'),
      throwsA(isA<DioException>()),
    );
    expect(adapter.requests.single.headers['Authorization'], isNull);
    expect(container.read(authProvider).session?.token, 'tok-1');
  });

  test('login parses the backend response and persists the session',
      () async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    // Same shape as POST /auth/login in the FastAPI backend.
    adapter = _FakeAdapter(200,
        '{"access_token":"jwt-abc","token_type":"bearer",'
        '"user":{"id":7,"name":"Nikolas","email":"nikolas@example.com"}}');
    container.read(dioProvider).httpClientAdapter = adapter;

    await container
        .read(authProvider.notifier)
        .login(email: 'nikolas@example.com', password: 'rahasia123');

    expect(adapter.requests.single.path, '/auth/login');
    expect(adapter.requests.single.data,
        {'email': 'nikolas@example.com', 'password': 'rahasia123'});
    expect(container.read(authProvider).session?.token, 'jwt-abc');
    expect(prefs.getString('access_token'), 'jwt-abc');
    expect(prefs.getString('user_name'), 'Nikolas');
    expect(prefs.getString('user_email'), 'nikolas@example.com');
  });

  test('a late 401 for an old token does not log out the current session',
      () async {
    await setUpWith(200);
    await container.read(authProvider.notifier).expireSession('old-token');
    expect(container.read(authProvider).session?.token, 'tok-1');
    expect(container.read(authProvider).sessionExpired, isFalse);
  });
}
