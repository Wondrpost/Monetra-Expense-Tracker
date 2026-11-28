import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Theme-aware palette. Registered as a [ThemeExtension] so that widgets read
/// colors via `context.sky` and the day/night switch animates through [lerp].
@immutable
class SkyPalette extends ThemeExtension<SkyPalette> {
  const SkyPalette({
    required this.background,
    required this.surface,
    required this.border,
    required this.accent,
    required this.onAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.income,
    required this.expense,
    required this.warning,
    required this.headerStart,
    required this.headerEnd,
    required this.onHeader,
    required this.onHeaderMuted,
    required this.starA,
    required this.starB,
    required this.shadow,
  });

  final Color background;
  final Color surface;
  final Color border;
  final Color accent;
  final Color onAccent;
  final Color textPrimary;
  final Color textSecondary;
  final Color income;
  final Color expense;
  final Color warning;
  final Color headerStart;
  final Color headerEnd;
  final Color onHeader;
  final Color onHeaderMuted;
  final Color starA;
  final Color starB;
  final Color shadow;

  static const SkyPalette night = SkyPalette(
    background: AppColors.background,
    surface: AppColors.surface,
    border: AppColors.border,
    accent: AppColors.accent,
    onAccent: AppColors.onAccent,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    income: AppColors.income,
    expense: AppColors.expense,
    warning: AppColors.warning,
    headerStart: AppColors.background,
    headerEnd: AppColors.surface,
    onHeader: AppColors.textPrimary,
    onHeaderMuted: AppColors.textSecondary,
    starA: Colors.white,
    starB: AppColors.accent,
    shadow: Color(0x42000000),
  );

  static const SkyPalette day = SkyPalette(
    background: AppColors.dayBackground,
    surface: AppColors.daySurface,
    border: AppColors.dayBorder,
    accent: AppColors.dayAccent,
    onAccent: Colors.white,
    textPrimary: AppColors.dayTextPrimary,
    textSecondary: AppColors.dayTextSecondary,
    income: AppColors.dayIncome,
    expense: AppColors.dayExpense,
    warning: AppColors.dayWarning,
    headerStart: AppColors.dayAccent,
    headerEnd: AppColors.dayHeaderEnd,
    onHeader: Colors.white,
    onHeaderMuted: Color(0xFFE0F2FE),
    starA: Colors.white,
    starB: Color(0xFFE0F2FE),
    shadow: Color(0x330284C7),
  );

  @override
  SkyPalette copyWith({
    Color? background,
    Color? surface,
    Color? border,
    Color? accent,
    Color? onAccent,
    Color? textPrimary,
    Color? textSecondary,
    Color? income,
    Color? expense,
    Color? warning,
    Color? headerStart,
    Color? headerEnd,
    Color? onHeader,
    Color? onHeaderMuted,
    Color? starA,
    Color? starB,
    Color? shadow,
  }) {
    return SkyPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      border: border ?? this.border,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      income: income ?? this.income,
      expense: expense ?? this.expense,
      warning: warning ?? this.warning,
      headerStart: headerStart ?? this.headerStart,
      headerEnd: headerEnd ?? this.headerEnd,
      onHeader: onHeader ?? this.onHeader,
      onHeaderMuted: onHeaderMuted ?? this.onHeaderMuted,
      starA: starA ?? this.starA,
      starB: starB ?? this.starB,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  SkyPalette lerp(ThemeExtension<SkyPalette>? other, double t) {
    if (other is! SkyPalette) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return SkyPalette(
      background: l(background, other.background),
      surface: l(surface, other.surface),
      border: l(border, other.border),
      accent: l(accent, other.accent),
      onAccent: l(onAccent, other.onAccent),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      income: l(income, other.income),
      expense: l(expense, other.expense),
      warning: l(warning, other.warning),
      headerStart: l(headerStart, other.headerStart),
      headerEnd: l(headerEnd, other.headerEnd),
      onHeader: l(onHeader, other.onHeader),
      onHeaderMuted: l(onHeaderMuted, other.onHeaderMuted),
      starA: l(starA, other.starA),
      starB: l(starB, other.starB),
      shadow: l(shadow, other.shadow),
    );
  }
}

extension SkyPaletteContext on BuildContext {
  SkyPalette get sky =>
      Theme.of(this).extension<SkyPalette>() ?? SkyPalette.night;
}
