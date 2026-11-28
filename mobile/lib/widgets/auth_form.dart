import 'dart:convert';

import 'package:flutter/material.dart';

import '../theme/sky_palette.dart';
import 'starry_header.dart';

/// Shared layout for Login/Register: starry curved header with the app
/// identity, and a rounded card holding the form, overlapping the curve.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    return Scaffold(
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Stack(
          children: [
            StarryHeader(
              height: 300,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.only(top: 28),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: p.accent.withValues(alpha: 0.18),
                            border: Border.all(
                                color: p.onHeader.withValues(alpha: 0.4)),
                          ),
                          child: Icon(Icons.account_balance_wallet_rounded,
                              color: p.onHeader, size: 30),
                        ),
                        const SizedBox(height: 12),
                        Text('Dompet Saya',
                            style: TextStyle(
                                color: p.onHeader,
                                fontSize: 22,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text('Catat pemasukan & pengeluaran harianmu',
                            style:
                                TextStyle(color: p.onHeaderMuted, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 200, 20, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
                    decoration: BoxDecoration(
                      color: p.surface,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: p.border),
                      boxShadow: [
                        BoxShadow(
                            color: p.shadow,
                            blurRadius: 24,
                            offset: const Offset(0, 10)),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(title,
                            style: TextStyle(
                                color: p.textPrimary,
                                fontSize: 20,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(subtitle,
                            style: TextStyle(
                                color: p.textSecondary, fontSize: 13)),
                        const SizedBox(height: 24),
                        child,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Clean, rounded input style shared by the auth forms.
InputDecoration authInputDecoration(
  SkyPalette p, {
  required String label,
  required IconData icon,
  Widget? suffixIcon,
}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    labelText: label,
    labelStyle: TextStyle(color: p.textSecondary),
    floatingLabelStyle: TextStyle(color: p.accent),
    prefixIcon: Icon(icon, color: p.textSecondary, size: 20),
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: p.background,
    enabledBorder: border(p.border),
    disabledBorder: border(p.border.withValues(alpha: 0.5)),
    focusedBorder: border(p.accent, 1.5),
    errorBorder: border(p.expense),
    focusedErrorBorder: border(p.expense, 1.5),
    errorStyle: TextStyle(color: p.expense),
  );
}

/// Full-width primary button with a loading state.
class AuthSubmitButton extends StatelessWidget {
  const AuthSubmitButton({
    super.key,
    required this.label,
    required this.loading,
    required this.onPressed,
  });

  final String label;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    return FilledButton(
      onPressed: loading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: p.accent,
        foregroundColor: p.onAccent,
        disabledBackgroundColor: p.accent.withValues(alpha: 0.5),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: loading
          ? SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                  strokeWidth: 2, color: p.onAccent),
            )
          : Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}

/// "Belum punya akun? Daftar" style link between Login and Register.
class AuthSwitchLink extends StatelessWidget {
  const AuthSwitchLink({
    super.key,
    required this.prompt,
    required this.action,
    required this.onTap,
  });

  final String prompt;
  final String action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    // Wrap (not Row) so narrow screens or large text sizes move the button to
    // a second line instead of overflowing.
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(prompt, style: TextStyle(color: p.textSecondary, fontSize: 13)),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(foregroundColor: p.accent),
          child: Text(action, style: const TextStyle(fontWeight: FontWeight.w700)),
        ),
      ],
    );
  }
}

/// Form validators. Rules mirror the backend schema.
class AuthValidators {
  AuthValidators._();

  static final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? name(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Nama wajib diisi';
    if (v.length > 100) return 'Nama maksimal 100 karakter';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email wajib diisi';
    if (!_emailRe.hasMatch(v)) return 'Format email tidak valid';
    return null;
  }

  static String? loginPassword(String? value) =>
      (value == null || value.isEmpty) ? 'Password wajib diisi' : null;

  static String? newPassword(String? value) {
    if (value == null || value.isEmpty) return 'Password wajib diisi';
    if (value.length < 8) return 'Password minimal 8 karakter';
    // bcrypt only uses the first 72 bytes.
    if (utf8.encode(value).length > 72) {
      return 'Password terlalu panjang (maks. 72 karakter)';
    }
    return null;
  }
}
