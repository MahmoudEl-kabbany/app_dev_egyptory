import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/state/session_state.dart';
import '../../../core/state/settings_state.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../../profile/data/profile_repository.dart';

/// OWNER: Mahmoud Magdy. Styled after Onboarding.png (poster header, name field,
/// role cards). The save logic is unchanged. Creates `users/{uid}` + `publicProfiles/{uid}`
/// with a name and role. TODO(magdy): photo, gender, birth year, nationality,
/// languages, home city, and a "show this?" toggle for each (Fig. 8 profile card).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _name = TextEditingController();
  UserRole _role = UserRole.traveler;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final session = context.read<SessionState>();
    final fbUser = session.firebaseUser;
    if (fbUser == null || _name.text.trim().isEmpty) return;
    setState(() => _busy = true);
    try {
      await context.read<ProfileRepository>().saveProfile(AppUser(
            uid: fbUser.uid,
            displayName: _name.text.trim(),
            email: fbUser.email,
            role: _role,
            locale: context.read<SettingsState>().languageCode,
          ));
      // No navigation needed: SessionState becomes `ready` and the router redirects.
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.lang;
    return PosterSheetPage(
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
        AppButton(l10n.auth_continue, loading: _busy, onPressed: _busy ? null : _save),
        Center(child: TextButton(onPressed: () => context.read<SessionState>().signOut(), child: Text(l10n.auth_signOut))),
      ],
    );
  }
}
