import 'package:dio/dio.dart';

/// Adds `Authorization: Bearer <token>` to every request and reports a 401
/// on an authenticated request so the app can end the session.
///
/// Login/register are excluded: a 401 there means "wrong password", not
/// "session expired".
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.readToken, required this.onUnauthorized});

  /// Returns the current token, or null when logged out.
  final String? Function() readToken;

  /// Called with the token that the server rejected.
  final void Function(String rejectedToken) onUnauthorized;

  static const _sentTokenKey = 'authToken';

  static bool _isAuthEndpoint(String path) =>
      path.startsWith('/auth/login') || path.startsWith('/auth/register');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = readToken();
    if (token != null && !_isAuthEndpoint(options.path)) {
      options.headers['Authorization'] = 'Bearer $token';
      // Remember which token this request used (see onError).
      options.extra[_sentTokenKey] = token;
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final sentToken = err.requestOptions.extra[_sentTokenKey];
    if (err.response?.statusCode == 401 && sentToken is String) {
      onUnauthorized(sentToken);
    }
    handler.next(err);
  }
}
