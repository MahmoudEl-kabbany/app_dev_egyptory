import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/state/session_state.dart';
import '../../../core/state/settings_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/widgets.dart';
import '../../profile/data/profile_repository.dart';

/// OWNER: Mahmoud Magdy. STARTER: creates `users/{uid}` + `publicProfiles/{uid}`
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
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            PosterTitle(l10n.auth_onboardingTitle),
            const SizedBox(height: AppSpacing.lg),
            TextField(controller: _name, decoration: InputDecoration(labelText: l10n.auth_displayName)),
            const SizedBox(height: AppSpacing.lg),
            RadioGroup<UserRole>(
              groupValue: _role,
              onChanged: (v) => setState(() => _role = v ?? UserRole.traveler),
              child: Column(
                children: [
                  RadioListTile(value: UserRole.traveler, title: Text(l10n.auth_roleTraveler)),
                  RadioListTile(value: UserRole.restaurantOwner, title: Text(l10n.auth_roleOwner)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(onPressed: _busy ? null : _save, child: Text(l10n.auth_continue)),
            TextButton(onPressed: () => context.read<SessionState>().signOut(), child: Text(l10n.auth_signOut)),
          ],
        ),
      ),
    );
  }
}
