import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import 'home_screen.dart';
import 'login_screen.dart';

/// Root route: HomeScreen when a token is stored, LoginScreen otherwise.
/// Rebuilds automatically on login, logout, and 401-triggered expiry.
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loggedIn = ref.watch(authProvider.select((s) => s.isLoggedIn));
    return loggedIn ? const HomeScreen() : const LoginScreen();
  }
}
