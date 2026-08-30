import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../application/auth_controller.dart';
import '../../application/auth_state.dart';

class LoginForm extends ConsumerStatefulWidget {
  const LoginForm({super.key});

  @override
  ConsumerState<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  /// Toggles between `/auth/login` (ADMIN/EMPLOYEE) and `/master-auth/login`
  /// (MASTER) — same form, different backend endpoint (CLAUDE.md Phase 15B).
  bool _masterMode = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    final isSubmitting = ref.read(authControllerProvider).status == AuthStatus.authenticating;
    if (isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;
    ref.read(authControllerProvider.notifier).login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
          asMaster: _masterMode,
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isSubmitting = authState.status == AuthStatus.authenticating;

    // A failed attempt never leaves the password in the field — the
    // username is kept so the user doesn't have to retype it.
    ref.listen<AuthState>(authControllerProvider, (previous, next) {
      final justFailed = previous?.status == AuthStatus.authenticating &&
          next.status == AuthStatus.unauthenticated &&
          next.errorMessage != null;
      if (justFailed) {
        _passwordController.clear();
      }
    });

    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Email',
            controller: _emailController,
            enabled: !isSubmitting,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            validator: (value) => Validators.required(value, fieldName: 'Email'),
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Password',
            controller: _passwordController,
            enabled: !isSubmitting,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            validator: (value) => Validators.required(value, fieldName: 'Password'),
            onFieldSubmitted: (_) => _submit(),
            suffixIcon: IconButton(
              icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
              tooltip: _obscurePassword ? 'Show password' : 'Hide password',
              onPressed: isSubmitting ? null : () => setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
          if (authState.errorMessage != null) ...[
            const SizedBox(height: 16),
            Text(
              authState.errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 24),
          AppButton(label: _masterMode ? 'Master Sign In' : 'Sign In', isLoading: isSubmitting, onPressed: _submit),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: isSubmitting ? null : () => setState(() => _masterMode = !_masterMode),
              child: Text(_masterMode ? 'Back to regular sign in' : 'Master Admin sign in'),
            ),
          ),
        ],
      ),
    );
  }
}
