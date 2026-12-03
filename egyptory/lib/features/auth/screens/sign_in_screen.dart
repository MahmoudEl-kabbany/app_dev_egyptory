import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../data/auth_repository.dart';

/// OWNER: Mahmoud Magdy. STARTER screen: functional email/password sign-in
/// and sign-up so the team can test from day one. Restyle it freely.
///
/// After a successful sign-in you don't navigate yourself: SessionState
/// changes and the router redirect sends the user to onboarding or home.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, this.isSignUp = false});

  final bool isSignUp;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = context.read<AuthRepository>();
    try {
      if (widget.isSignUp) {
        await auth.signUp(_email.text, _password.text);
      } else {
        await auth.signIn(_email.text, _password.text);
      }
    } on FirebaseAuthException catch (e) {
      setState(() => _error = e.message ?? e.code); // TODO(magdy): localized messages
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final from = GoRouterState.of(context).uri.queryParameters['from'];
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            const SizedBox(height: AppSpacing.xl),
            const PosterTitle('Egyptory', size: 64),
            Text(widget.isSignUp ? l10n.auth_signUpTitle : l10n.auth_signInTitle,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.lg),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: InputDecoration(labelText: l10n.auth_email),
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: InputDecoration(labelText: l10n.auth_password),
              onSubmitted: (_) => _submit(),
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: _busy ? null : _submit,
              child: _busy
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(widget.isSignUp ? l10n.auth_signUp : l10n.auth_signIn),
            ),
            TextButton(
              onPressed: () {
                final target = widget.isSignUp ? AppRoutes.signIn : AppRoutes.signUp;
                context.go(from == null ? target : Uri(path: target, queryParameters: {'from': from}).toString());
              },
              child: Text(widget.isSignUp ? l10n.auth_haveAccount : l10n.auth_noAccount),
            ),
          ],
        ),
      ),
    );
  }
}
