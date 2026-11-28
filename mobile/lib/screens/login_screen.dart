import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../services/api_error.dart';
import '../theme/sky_palette.dart';
import '../widgets/auth_form.dart';
import '../widgets/snack.dart';
import 'register_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);
    try {
      await ref.read(authProvider.notifier).login(
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text,
          );
      // On success AuthGate replaces this screen with HomeScreen.
    } catch (e) {
      if (mounted) showAppSnack(context, authErrorMessage(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openRegister() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    return AuthLayout(
      title: 'Masuk ke akun Anda',
      subtitle: 'Gunakan email dan password yang terdaftar.',
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('login-email'),
                controller: _emailCtrl,
                enabled: !_loading,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                style: TextStyle(color: p.textPrimary),
                decoration: authInputDecoration(p,
                    label: 'Email', icon: Icons.alternate_email_rounded),
                validator: AuthValidators.email,
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('login-password'),
                controller: _passwordCtrl,
                enabled: !_loading,
                obscureText: _obscure,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => _submit(),
                style: TextStyle(color: p.textPrimary),
                decoration: authInputDecoration(
                  p,
                  label: 'Password',
                  icon: Icons.lock_outline_rounded,
                  suffixIcon: IconButton(
                    tooltip:
                        _obscure ? 'Tampilkan password' : 'Sembunyikan password',
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: p.textSecondary,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: AuthValidators.loginPassword,
              ),
              const SizedBox(height: 24),
              AuthSubmitButton(
                key: const Key('login-submit'),
                label: 'Masuk',
                loading: _loading,
                onPressed: _submit,
              ),
              const SizedBox(height: 4),
              AuthSwitchLink(
                prompt: 'Belum punya akun?',
                action: 'Daftar',
                onTap: _loading ? null : _openRegister,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
