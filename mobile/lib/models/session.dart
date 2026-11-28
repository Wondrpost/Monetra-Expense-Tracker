import 'package:flutter/foundation.dart';

/// The logged-in user's session as stored on the device.
@immutable
class Session {
  final String token;
  final String name;
  final String email;

  const Session({required this.token, required this.name, required this.email});

  /// Parses the backend auth response:
  /// `{"access_token": "...", "token_type": "bearer", "user": {"id", "name", "email"}}`.
  factory Session.fromAuthResponse(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>;
    return Session(
      token: json['access_token'] as String,
      name: user['name'] as String,
      email: user['email'] as String,
    );
  }
}
