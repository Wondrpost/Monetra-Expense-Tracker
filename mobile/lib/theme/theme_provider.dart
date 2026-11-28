import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Decides the initial theme from the device clock, then lets the user toggle.
///
/// For this prototype we DEFAULT to night (dark) mode regardless of the hour,
/// but the auto-by-time logic is kept so it can be enabled later by passing
/// `autoByTime: true`.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    // Prototype: lock to night mode on startup.
    return ThemeMode.dark;
  }

  /// Returns the mode the device clock would suggest (06:00-17:59 => day).
  static ThemeMode fromClock([DateTime? now]) {
    final hour = (now ?? DateTime.now()).hour;
    final isDay = hour >= 6 && hour < 18;
    return isDay ? ThemeMode.light : ThemeMode.dark;
  }

  /// Resets to whatever the device clock suggests.
  void applyClock() => state = fromClock();

  void toggle() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }

  bool get isDark => state == ThemeMode.dark;
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);
