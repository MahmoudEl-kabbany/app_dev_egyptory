import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/state/session_state.dart';
import '../../../core/state/settings_state.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../../profile/screens/profile_editor.dart';

/// Name and role stay in memory until the optional details step completes.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _name = TextEditingController();
  UserRole _role = UserRole.traveler;
  bool _invalidName = false;
  bool _details = false;
  AppUser? _draft;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _continue() {
    if (_name.text.trim().isEmpty) {
      setState(() => _invalidName = true);
      return;
    }
    final account = context.read<SessionState>().firebaseUser;
    if (account == null) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _draft = AppUser(
        uid: account.uid,
        email: account.email,
        displayName: _name.text.trim(),
        role: _role,
        locale: context.read<SettingsState>().languageCode,
      );
      _details = true;
    });
  }

  Future<void> _signOut() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<SessionState>().signOut();
    } catch (error) {
      if (mounted) showErrorSnackBar(messenger, error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.lang;
    return IndexedStack(
      index: _details ? 1 : 0,
      children: [
        PosterSheetPage(
          art: PosterArtStyle.nileDawn,
          children: [
            Text(
              AppTextStyles.upper(lang, l10n.ui_auth_onboardingKicker),
              style: AppTextStyles.label(lang).copyWith(letterSpacing: 1.6),
            ),
            const SizedBox(height: 6),
            PosterTitle(l10n.ui_auth_onboardingHeadline, size: 46),
            const SizedBox(height: 12),
            LabeledTextField(
              label: l10n.auth_displayName,
              hint: l10n.ui_auth_nameHint,
              leadingIcon: Icons.person_outline_rounded,
              controller: _name,
              errorText: _invalidName ? l10n.auth_nameRequired : null,
              onChanged: (value) {
                if (_invalidName && value.trim().isNotEmpty) setState(() => _invalidName = false);
              },
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 4, top: 16, bottom: 8),
              child: Text(AppTextStyles.upper(lang, l10n.ui_auth_iAm), style: AppTextStyles.label(lang)),
            ),
            OptionCard(
              icon: Icons.explore_outlined,
              title: l10n.ui_auth_roleTravelerTitle,
              subtitle: l10n.ui_auth_roleTravelerBody,
              selected: _role == UserRole.traveler,
              onTap: () => setState(() => _role = UserRole.traveler),
            ),
            const SizedBox(height: 10),
            OptionCard(
              icon: Icons.restaurant_rounded,
              title: l10n.ui_auth_roleOwnerTitle,
              subtitle: l10n.ui_auth_roleOwnerBody,
              selected: _role == UserRole.restaurantOwner,
              onTap: () => setState(() => _role = UserRole.restaurantOwner),
            ),
            const SizedBox(height: 20),
            AppButton(l10n.auth_continue, onPressed: _continue),
            Center(
              child: TextButton(
                onPressed: _signOut,
                child: Text(l10n.auth_signOut),
              ),
            ),
          ],
        ),
        if (_draft != null)
          ProfileEditor(
            profile: _draft!,
            mode: ProfileMode.onboarding,
            active: _details,
            onBack: () => setState(() => _details = false),
          ),
      ],
    );
  }
}
