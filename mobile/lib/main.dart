import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'providers/auth_provider.dart';
import 'screens/auth_gate.dart';
import 'theme/app_theme.dart';
import 'theme/theme_provider.dart';
import 'widgets/snack.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final rootMessengerKey = GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);
  // Loaded before runApp so the stored session is read synchronously and the
  // first frame already shows the right screen (Login or Home).
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      // Riverpod 3 retries failed providers automatically (up to 10x with
      // backoff). Disable it so connection errors surface immediately and the
      // user decides when to retry via the "Coba Lagi" button.
      retry: (retryCount, error) => null,
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const ExpenseTrackerApp(),
    ),
  );
}

class ExpenseTrackerApp extends ConsumerWidget {
  /// [theme]/[darkTheme] default to the Sky themes. Tests pass plain themes
  /// so no Google Fonts download is attempted.
  const ExpenseTrackerApp({super.key, this.theme, this.darkTheme});

  final ThemeData? theme;
  final ThemeData? darkTheme;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AuthState>(authProvider, (previous, next) {
      if ((previous?.isLoggedIn ?? false) != next.isLoggedIn) {
        // Login, logout, or expiry: drop pushed routes (Register, Add,
        // Statistics, dialogs) so the AuthGate at the root is visible.
        rootNavigatorKey.currentState?.popUntil((route) => route.isFirst);
      }
      if (next.sessionExpired && !(previous?.sessionExpired ?? false)) {
        rootMessengerKey.currentState
          ?..hideCurrentSnackBar()
          ..showSnackBar(buildAppSnack(
              'Sesi Anda berakhir. Silakan masuk kembali.',
              error: true));
      }
    });

    final mode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'Monetra Expense Tracker',
      debugShowCheckedModeBanner: false,
      navigatorKey: rootNavigatorKey,
      scaffoldMessengerKey: rootMessengerKey,
      theme: theme ?? AppTheme.daySkyTheme,
      darkTheme: darkTheme ?? AppTheme.nightSkyTheme,
      themeMode: mode,
      // Smoothly cross-fades colors (SkyPalette.lerp) when toggling.
      themeAnimationDuration: const Duration(milliseconds: 450),
      themeAnimationCurve: Curves.easeInOut,
      home: const AuthGate(),
    );
  }
}
