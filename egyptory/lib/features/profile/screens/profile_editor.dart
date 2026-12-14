import 'dart:typed_data';

import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../data/profile_codes.dart';
import '../data/profile_photos.dart';
import '../data/profile_repository.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/profile_choice.dart';

enum ProfileMode { onboarding, edit, privacy }

class ProfileEditorRoute extends StatelessWidget {
  const ProfileEditorRoute(this.mode, {super.key});
  final ProfileMode mode;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<SessionState>().user;
    if (user == null) return const SizedBox.shrink();
    return ProfileEditor(key: ValueKey(user.uid), profile: user, mode: mode);
  }
}

class ProfileEditor extends StatefulWidget {
  const ProfileEditor({
    super.key,
    required this.profile,
    required this.mode,
    this.onBack,
    this.active = true,
  });
  final bool active;
  final AppUser profile;
  final ProfileMode mode;
  final VoidCallback? onBack;

  @override
  State<ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends State<ProfileEditor> {
  final _form = GlobalKey<FormState>();
  late final _initial = widget.profile;
  late final _name = TextEditingController(text: _initial.displayName);
  late final _year = TextEditingController(text: _initial.birthYear?.toString() ?? '');
  late var _gender = _initial.gender;
  late var _country = _initial.nationality;
  late final _languages = [..._initial.languages];
  late var _city = _initial.homeCityId;
  late var _visibility = _initial.visibility;
  late final _cities = context.read<PlacesRepository>().watchCities();
  Uint8List? _photo;
  String _contentType = 'image/jpeg';
  bool _removePhoto = false;
  bool _busy = false;
  bool _needsCleanup = false;
  Reference? _discardUpload;
  bool _retrySkip = false;
  bool _requiresSignIn = false;
  String? _error;
  bool get _onboarding => widget.mode == ProfileMode.onboarding;
  bool get _privacy => widget.mode == ProfileMode.privacy;

  @override
  void initState() {
    super.initState();
    if (widget.mode == ProfileMode.edit) _resumePhotoCleanup();
  }

  Future<void> _resumePhotoCleanup() async {
    final uid = widget.profile.uid;
    try {
      await context.read<ProfileRepository>().removePendingPhotos(uid, (url) {
        if (!mounted) throw StateError('Editor closed');
        return ProfilePhotos(context.read<FirebaseStorage>()).removePrevious(uid, url);
      });
    } catch (_) {
      // The private queue remains available on the next edit or removal.
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _year.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      final type = file.mimeType ?? (file.name.toLowerCase().endsWith('.png') ? 'image/png' : 'image/jpeg');
      setState(() {
        _photo = bytes;
        _contentType = type;
        _removePhoto = false;
        _error = null;
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.profile_photoError)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _signInAgain() async {
    if (_busy) return;
    final router = GoRouter.of(context);
    setState(() => _busy = true);
    try {
      await context.read<SessionState>().signOut();
      router.go(AppRoutes.signIn);
    } on FirebaseException {
      if (mounted) setState(() => _error = context.l10n.common_error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save({bool skip = false}) async {
    if (_busy) return;
    if (!skip && !_needsCleanup) {
      final invalid = _form.currentState!.validateGranularly();
      if (invalid.isNotEmpty) {
        await Scrollable.ensureVisible(invalid.first.context, alignment: .25);
        return;
      }
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final messenger = ScaffoldMessenger.of(context);
    final repository = context.read<ProfileRepository>();
    final base = _onboarding ? widget.profile : _initial;
    ProfilePhotos? photos;
    Reference? uploaded;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_onboarding) {
        final authenticated = await context.read<SessionState>().canFinishOnboarding(base.uid);
        if (!mounted) return;
        if (!authenticated) {
          setState(() {
            _requiresSignIn = true;
            _error = context.l10n.auth_sessionExpired;
          });
          return;
        }
      }
      if (_discardUpload != null || (!skip && (_photo != null || _removePhoto || _needsCleanup))) {
        photos = ProfilePhotos(context.read<FirebaseStorage>());
      }
      if (_discardUpload case final ref?) {
        await photos!.remove(ref);
        _discardUpload = null;
      }
      if (!_needsCleanup) {
        String? url = _removePhoto ? null : base.photoUrl;
        if (!skip && _photo != null) {
          uploaded = await photos!.upload(base.uid, _photo!, _contentType);
          url = await uploaded.getDownloadURL();
        }
        final user = skip
            ? base
            : AppUser(
                uid: base.uid,
                email: base.email,
                role: base.role,
                locale: base.locale,
                displayName: _onboarding ? base.displayName : _name.text.trim(),
                photoUrl: url,
                gender: _gender,
                birthYear: int.tryParse(_year.text.trim()),
                nationality: _country,
                languages: [..._languages],
                homeCityId: _city,
                visibility: _visibility,
              );
        final saved = await repository.saveProfile(user, original: _onboarding ? null : _initial);
        if (!saved && uploaded != null) await photos!.remove(uploaded);
        uploaded = null;
        _needsCleanup = !skip && base.photoUrl != null && base.photoUrl != url;
      }
      if (_needsCleanup) {
        await repository.removePendingPhotos(base.uid, (url) => photos!.removePrevious(base.uid, url));
        _needsCleanup = false;
      }
      if (!mounted) return;
      if (_onboarding) {
        await context.read<SessionState>().refreshAfterOnboarding(base.uid);
      } else {
        context.pop();
      }
    } catch (error, stack) {
      debugPrint('Profile save failed: ${error is FirebaseException ? error.code : error.runtimeType}');
      debugPrintStack(stackTrace: stack, maxFrames: 6);
      if (mounted) {
        setState(() {
          _retrySkip = skip;
          _error = _needsCleanup ? context.l10n.profile_photoCleanup : context.l10n.profile_saveError;
        });
        if (_onboarding && !_needsCleanup) showErrorSnackBar(messenger, error);
      }
      if (uploaded != null) {
        _discardUpload = uploaded;
        try {
          await photos!.remove(uploaded);
          _discardUpload = null;
        } on FirebaseException {
          // A retry cleans up this unreferenced upload before attempting another.
        }
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _chooseCountry() async {
    final code = await pickProfileChoice(
      context,
      context.l10n.profile_nationality,
      profileCountries,
      allowClear: true,
    );
    if (mounted && code != null) setState(() => _country = code.isEmpty ? null : code);
  }

  Future<void> _addLanguage() async {
    final choices = Map.of(profileLanguages)..removeWhere((key, _) => _languages.contains(key));
    final code = await pickProfileChoice(context, context.l10n.profile_addLanguage, choices);
    if (mounted && code != null) setState(() => _languages.add(code));
  }

  Widget _photoField() {
    final l = context.l10n;
    final url = _removePhoto ? null : _initial.photoUrl?.trim();
    final hasPhoto = _photo != null || (url?.isNotEmpty ?? false);
    return Row(
      children: [
        InitialsAvatar(
          widget.profile.displayName,
          size: 56,
          photoUrl: url,
          image: _photo == null ? null : MemoryImage(_photo!),
          onTap: _onboarding ? null : profileTap(context, widget.profile.uid),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Wrap(
            children: [
              TextButton(
                onPressed: _pickPhoto,
                child: Text(hasPhoto ? l.profile_changePhoto : l.profile_choosePhoto),
              ),
              if (hasPhoto)
                TextButton(
                  onPressed: () => setState(() {
                    _photo = null;
                    _removePhoto = true;
                  }),
                  child: Text(l.profile_removePhoto),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _details() {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        _photoField(),
        if (!_onboarding)
          LabeledTextField(
            label: l.auth_displayName,
            controller: _name,
            validator: (s) => s == null || s.trim().isEmpty ? l.auth_nameRequired : null,
          ),
        DropdownButtonFormField<Gender>(
          initialValue: _gender,
          decoration: InputDecoration(labelText: l.profile_gender),
          items: [
            DropdownMenuItem(value: Gender.unspecified, child: Text(l.profile_none)),
            DropdownMenuItem(value: Gender.female, child: Text(l.profile_female)),
            DropdownMenuItem(value: Gender.male, child: Text(l.profile_male)),
          ],
          onChanged: (v) => setState(() => _gender = v ?? Gender.unspecified),
        ),
        LabeledTextField(
          label: l.profile_birthYear,
          controller: _year,
          hint: '1995',
          keyboardType: TextInputType.number,
          validator: (s) {
            final text = s?.trim() ?? '';
            if (text.isEmpty) return null;
            final year = int.tryParse(text);
            return text.length == 4 && year != null && year >= 1900 && year <= DateTime.now().year
                ? null
                : l.profile_yearError;
          },
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListTile(
                title: Text(l.profile_nationality),
                subtitle: Text(profileCountries[_country] ?? _country ?? l.profile_none),
                trailing: const Icon(Icons.expand_more),
                onTap: _chooseCountry,
              ),
              ListTile(
                title: Text(l.profile_languages),
                trailing: IconButton(
                  icon: const Icon(Icons.add),
                  tooltip: l.profile_addLanguage,
                  onPressed: _addLanguage,
                ),
                onTap: _addLanguage,
              ),
              if (_languages.isNotEmpty)
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final code in _languages)
                      InputChip(
                        label: Text(profileLanguages[code] ?? code),
                        onDeleted: () => setState(() => _languages.remove(code)),
                      ),
                  ],
                ),
              StreamBuilder<List<City>>(
                stream: _cities,
                builder: (context, snap) {
                  final choices = {for (final c in snap.data ?? <City>[]) c.id: c.nameEn};
                  return ListTile(
                    title: Text(l.profile_homeCity),
                    subtitle: Text(
                      choices[_city] ??
                          _city ??
                          (choices.isEmpty ? l.profile_cityUnavailable : l.profile_none),
                    ),
                    trailing: const Icon(Icons.expand_more),
                    enabled: choices.isNotEmpty || _city != null,
                    onTap: () async {
                      final code = await pickProfileChoice(
                        context,
                        l.profile_homeCity,
                        choices,
                        allowClear: true,
                      );
                      if (mounted && code != null) setState(() => _city = code.isEmpty ? null : code);
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _switches() {
    final l = context.l10n;
    final v = _visibility;
    Widget toggle(String title, bool value, ProfileVisibility Function(bool) update) => SwitchListTile(
      title: Text(title),
      value: value,
      onChanged: (b) => setState(() => _visibility = update(b)),
    );
    return AppCard(
      tone: AppCardTone.soft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.profile_publicHint),
          toggle(l.profile_gender, v.gender, (b) => v.copyWith(gender: b)),
          toggle(l.profile_age, v.age, (b) => v.copyWith(age: b)),
          toggle(l.profile_nationality, v.nationality, (b) => v.copyWith(nationality: b)),
          toggle(l.profile_languages, v.languages, (b) => v.copyWith(languages: b)),
          toggle(l.profile_homeCity, v.homeCity, (b) => v.copyWith(homeCity: b)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return PopScope(
      canPop: !widget.active || (!_busy && !_onboarding),
      onPopInvokedWithResult: (popped, _) {
        if (!popped && widget.active && !_busy && _onboarding) widget.onBack?.call();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: _busy ? null : () => _onboarding ? widget.onBack!() : context.pop()),
          title: Text(_onboarding ? l.auth_details : (_privacy ? l.profile_privacy : l.profile_edit)),
        ),
        body: SafeArea(
          child: Form(
            key: _form,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.screen),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [
                  IgnorePointer(
                    ignoring: _busy || _needsCleanup,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.md,
                      children: [if (!_privacy) _details(), if (_onboarding || _privacy) _switches()],
                    ),
                  ),
                  if (_error != null && (!_onboarding || _requiresSignIn || _needsCleanup))
                    Semantics(
                      liveRegion: true,
                      child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                    ),
                  if (_requiresSignIn)
                    AppButton(l.auth_signIn, loading: _busy, onPressed: _signInAgain)
                  else
                    AppButton(
                      _error != null ? l.common_retry : (_onboarding ? l.auth_finish : l.common_save),
                      loading: _busy,
                      onPressed: _busy ? null : () => _save(skip: _error != null && _retrySkip),
                    ),
                  if (_onboarding && !_requiresSignIn)
                    TextButton(onPressed: _busy ? null : () => _save(skip: true), child: Text(l.auth_skip))
                  else if (!_onboarding)
                    TextButton(onPressed: _busy ? null : () => context.pop(), child: Text(l.common_cancel)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
