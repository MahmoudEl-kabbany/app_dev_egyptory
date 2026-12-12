import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../data/auth_error_message.dart';
import '../data/auth_repository.dart';

/// OWNER: Mahmoud Magdy. Email/password sign-in and sign-up, styled after
/// SignIn.png and SignUp.png (poster header, white sheet, shared widgets).
/// The submit logic (`_submit`) is unchanged.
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
  final _confirm = TextEditingController(); // sign-up only: UI check, never sent anywhere
  bool _busy = false;
  String? _error;
  String? _emailError;
  String? _confirmError;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
      _emailError = null;
    });
    final auth = context.read<AuthRepository>();
    try {
      if (widget.isSignUp) {
        await auth.signUp(_email.text, _password.text);
      } else {
        await auth.signIn(_email.text, _password.text);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) setState(() => _error = authErrorMessage(context.l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _sendPasswordReset() async {
    final email = _email.text.trim();
    if (email.isEmpty) {
      setState(() => _emailError = context.l10n.auth_resetEmailRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _emailError = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await context.read<AuthRepository>().sendPasswordReset(email);
      messenger.showSnackBar(SnackBar(content: Text(l10n.auth_resetSent)));
    } on FirebaseAuthException catch (error) {
      if (error.code == 'user-not-found') {
        messenger.showSnackBar(SnackBar(content: Text(l10n.auth_resetSent)));
      } else if (mounted) {
        setState(() => _emailError = authErrorMessage(l10n, error));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Sign-up only: the confirm field is a UI check. If the two passwords differ
  /// nothing is sent; otherwise this is exactly [_submit].
  void _onSubmitPressed() {
    if (widget.isSignUp && _confirm.text != _password.text) {
      setState(() => _confirmError = context.l10n.ui_auth_passwordMismatch);
      return;
    }
    setState(() => _confirmError = null);
    _submit();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.lang;
    final from = GoRouterState.of(context).uri.queryParameters['from'];
    String withFrom(String target) =>
        from == null ? target : Uri(path: target, queryParameters: {'from': from}).toString();
    final signUp = widget.isSignUp;

    return PosterSheetPage(
      art: signUp ? PosterArtStyle.citadel : PosterArtStyle.temple,
      artHeight: signUp ? 190 : 230,
      sheetTop: signUp ? 150 : 190,
      onBack: () => context.go(withFrom(AppRoutes.welcome)),
      children: [
        const LogoWordmark(markSize: 32),
        const SizedBox(height: 14),
        PosterTitle(signUp ? l10n.ui_auth_signUpHeadline : l10n.ui_auth_signInHeadline, size: 46),
        const SizedBox(height: 4),
        Text(
          signUp ? l10n.ui_auth_signUpSubtitle : l10n.ui_auth_signInSubtitle,
          style: AppTextStyles.body(lang, size: 14, weight: FontWeight.w600, color: AppColors.inkMuted),
        ),
        const SizedBox(height: 12),
        LabeledTextField(
          label: l10n.auth_email,
          hint: l10n.ui_auth_emailHint,
          leadingIcon: Icons.mail_outline_rounded,
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          errorText: _emailError,
        ),
        const SizedBox(height: 12),
        LabeledTextField(
          label: l10n.auth_password,
          hint: signUp ? l10n.ui_auth_passwordHintSignUp : l10n.ui_auth_passwordHintSignIn,
          leadingIcon: Icons.lock_outline_rounded,
          controller: _password,
          obscureText: true,
          errorText: _error,
          textInputAction: signUp ? TextInputAction.next : TextInputAction.done,
          onFieldSubmitted: signUp ? null : (_) => _submit(),
        ),
        if (signUp) ...[
          const SizedBox(height: 12),
          LabeledTextField(
            label: l10n.ui_auth_confirmPassword,
            hint: l10n.ui_auth_confirmHint,
            leadingIcon: Icons.lock_outline_rounded,
            controller: _confirm,
            obscureText: true,
            errorText: _confirmError,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _onSubmitPressed(),
          ),
        ],
        if (!signUp)
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(onPressed: _busy ? null : _sendPasswordReset, child: Text(l10n.auth_forgotPassword)),
          ),
        const SizedBox(height: 22),
        AppButton(
          signUp ? l10n.ui_auth_createAccount : l10n.auth_signIn,
          loading: _busy,
          onPressed: _busy ? null : _onSubmitPressed,
        ),
        const SizedBox(height: 18),
        Center(
          child: Text.rich(
            TextSpan(
              style: AppTextStyles.body(lang, size: 14, weight: FontWeight.w600, color: AppColors.inkMuted),
              children: [
                TextSpan(text: '${signUp ? l10n.ui_auth_alreadyExploring : l10n.ui_auth_newHere} '),
                WidgetSpan(
                  alignment: PlaceholderAlignment.baseline,
                  baseline: TextBaseline.alphabetic,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context.go(withFrom(signUp ? AppRoutes.signIn : AppRoutes.signUp)),
                    child: Text(
                      signUp ? l10n.auth_signIn : l10n.ui_auth_createAccount,
                      style: AppTextStyles.body(lang, size: 14, weight: FontWeight.w800, color: AppColors.lapisBlue),
                    ),
                  ),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
