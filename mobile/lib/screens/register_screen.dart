import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../services/api_error.dart';
import '../theme/sky_palette.dart';
import '../widgets/auth_form.dart';
import '../widgets/snack.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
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
      await ref.read(authProvider.notifier).register(
            name: _nameCtrl.text.trim(),
            email: _emailCtrl.text.trim(),
            password: _passwordCtrl.text,
          );
      // On success the app pops back to the root, where AuthGate now shows
      // HomeScreen (see ExpenseTrackerApp).
    } catch (e) {
      if (mounted) {
        showAppSnack(context, authErrorMessage(e, isRegister: true),
            error: true);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.sky;
    return AuthLayout(
      title: 'Buat akun baru',
      subtitle: 'Data transaksi Anda tersimpan terpisah per akun.',
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const Key('register-name'),
                controller: _nameCtrl,
                enabled: !_loading,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                style: TextStyle(color: p.textPrimary),
                decoration: authInputDecoration(p,
                    label: 'Nama', icon: Icons.person_outline_rounded),
                validator: AuthValidators.name,
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('register-email'),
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
                key: const Key('register-password'),
                controller: _passwordCtrl,
                enabled: !_loading,
                obscureText: _obscure,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onFieldSubmitted: (_) => _submit(),
                style: TextStyle(color: p.textPrimary),
                decoration: authInputDecoration(
                  p,
                  label: 'Password (min. 8 karakter)',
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
                validator: AuthValidators.newPassword,
              ),
              const SizedBox(height: 24),
              AuthSubmitButton(
                key: const Key('register-submit'),
                label: 'Daftar',
                loading: _loading,
                onPressed: _submit,
              ),
              const SizedBox(height: 4),
              AuthSwitchLink(
                prompt: 'Sudah punya akun?',
                action: 'Masuk',
                onTap: _loading ? null : () => Navigator.of(context).maybePop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
