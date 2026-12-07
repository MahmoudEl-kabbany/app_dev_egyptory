import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/models/models.dart';
import '../../../core/router/routes.dart';
import '../../../core/services/local_cache.dart';
import '../../../core/services/location_service.dart';
import '../../../core/state/session_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/widgets.dart';
import '../../explore/data/places_repository.dart';
import '../snap_context.dart';
import '../snap_devices.dart';
import '../snap_paths.dart';
import '../snap_service.dart';
import '../widgets/snap_widgets.dart';
import '../widgets/wrong_match_sheet.dart';

/// Height of the photo area and where the sheet starts (Fig. 5).
const double snapPhotoHeight = 470;
const double snapSheetTop = 420;

/// LocalCache key (settings box) of the narration language, 'en' | 'ar'.
const String snapLangKey = 'snap_narrationLang';

/// OWNER: Rana Ali. Snap and Listen (Fig. 5): the photo with the GPS pill and
/// close button, then the sheet with the match, candidate chips, hint field,
/// player, length and language switches and "Wrong match?".
class SnapScreen extends StatefulWidget {
  const SnapScreen({super.key, this.placeId});

  /// From the place page; null from the nav button and the city hub.
  final String? placeId;

  @override
  State<SnapScreen> createState() => _SnapScreenState();
}

class _SnapScreenState extends State<SnapScreen> {
  late final SimulatedLocation _sim;
  late final NarrationPlayer _player;

  SnapContext? _ctx;
  Object? _ctxError;
  int _resolveRun = 0;
  bool _openedMap = false;

  Uint8List? _photo;
  bool _identifying = false;
  IdentifyResult? _result;
  SubElement? _selected;

  late String _lang;
  NarrationDepth _depth = NarrationDepth.short;
  NarrationResult? _narration;
  bool _narrationLoading = false;
  bool? _hasVoice;
  int _narrationRun = 0;

  bool _playing = false;
  int _elapsed = 0;
  Timer? _ticker;

  final _hint = TextEditingController();

  @override
  void initState() {
    super.initState();
    _sim = context.read<SimulatedLocation>()..addListener(_resolve);
    _player = context.read<NarrationPlayer>();
    _lang = _initialLang();
    _resolve();
    // Ready before the location map opens (read once, then cached).
    context.read<PlacesRepository>().subElementCounts().ignore();
    // Opened without a place (the camera button): the location map comes
    // first, on the device's position, to confirm or move the pin.
    if (widget.placeId == null) {
      _openedMap = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openMap();
      });
    }
  }

  @override
  void dispose() {
    _sim.removeListener(_resolve);
    _ticker?.cancel();
    if (_playing) unawaited(_player.stop());
    _hint.dispose();
    super.dispose();
  }

  /// The saved Snap language, else the profile's, else English.
  String _initialLang() {
    final saved = context.read<LocalCache>().get<String>(LocalCache.settingsBox, snapLangKey);
    final profile = context.read<SessionState>().user?.locale;
    return (saved ?? profile) == 'ar' ? 'ar' : 'en';
  }

  // ---- place context --------------------------------------------------------

  Future<void> _resolve() async {
    final run = ++_resolveRun;
    final places = context.read<PlacesRepository>();
    final location = context.read<LocationService>();
    final cache = context.read<LocalCache>();
    try {
      final pos = await currentSnapPosition(_sim, location);
      final here = pos.position;
      if (here != null) unawaited(saveLastSnapSpot(cache, here));
      final ctx = await resolveSnapContext(places: places, placeId: widget.placeId, position: pos.position, simulated: pos.simulated);
      if (!mounted || run != _resolveRun) return;
      final changed = !listEquals([for (final c in ctx.candidates) c.id], [for (final c in _ctx?.candidates ?? const <SubElement>[]) c.id]);
      setState(() {
        if (changed) _resetCapture();
        _ctx = ctx;
        _ctxError = null;
      });
      if (ctx.status == SnapContextStatus.needsLocation && !_openedMap) {
        _openedMap = true;
        _openMap();
      }
    } catch (e) {
      if (mounted && run == _resolveRun) setState(() => _ctxError = e);
    }
  }

  /// Opens the location map; on return the position is read again (also
  /// when "Use my real location" changed nothing in [SimulatedLocation]).
  Future<void> _openMap() async {
    await context.push(SnapPaths.location);
    if (mounted) await _resolve();
  }

  void _close() => context.canPop() ? context.pop() : context.go(AppRoutes.explore);

  // ---- capture and identify -------------------------------------------------

  void _resetCapture() {
    _stopPlayback();
    _photo = null;
    _identifying = false;
    _result = null;
    _selected = null;
    _narration = null;
    _hasVoice = null;
    _narrationRun++;
    _hint.clear();
  }

  Future<void> _pick({required bool camera}) async {
    final bytes = await context.read<SnapDevices>().pickPhoto(camera: camera);
    if (bytes == null || !mounted) return;
    setState(() {
      _resetCapture();
      _photo = bytes;
    });
    await _identify();
  }

  Future<void> _identify({String? hint}) async {
    final ctx = _ctx;
    final photo = _photo;
    if (ctx == null || photo == null || _identifying) return;
    setState(() => _identifying = true);
    final r = await context.read<SnapService>().identify(image: photo, candidates: ctx.candidates, hint: hint);
    if (!mounted) return;
    setState(() {
      _identifying = false;
      _result = r;
    });
    if (r.isMatch) _select(r.subElement!);
  }

  Future<void> _mic() async {
    final words = await context.read<SnapDevices>().listenOnce();
    if (!mounted) return;
    if (words == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.snap_micUnavailable)));
      return;
    }
    _hint.text = words;
    await _identify(hint: words);
  }

  // ---- narration ------------------------------------------------------------

  void _select(SubElement s) {
    setState(() => _selected = s);
    _loadNarration();
  }

  Future<void> _loadNarration() async {
    final sub = _selected;
    if (sub == null) return;
    final run = ++_narrationRun;
    _stopPlayback();
    setState(() {
      _narrationLoading = true;
      _narration = null;
      _hasVoice = null;
    });
    final service = context.read<SnapService>();
    final n = await service.narrate(subElement: sub, lang: _lang, depth: _depth);
    final voice = n.text.isEmpty ? true : await _player.hasVoice(_lang);
    if (!mounted || run != _narrationRun) return;
    setState(() {
      _narration = n;
      _hasVoice = voice;
      _narrationLoading = false;
      _elapsed = 0;
    });
  }

  void _setLang(String lang) {
    if (lang == _lang) return;
    setState(() => _lang = lang);
    unawaited(context.read<LocalCache>().put(LocalCache.settingsBox, snapLangKey, lang));
    _loadNarration();
  }

  void _setDepth(NarrationDepth d) {
    if (d == _depth) return;
    setState(() => _depth = d);
    _loadNarration();
  }

  int get _total => _narration == null ? 0 : estimateSpeechSeconds(_narration!.text, _lang);

  bool get _canPlay => _narration != null && _narration!.text.isNotEmpty && _hasVoice == true;

  void _togglePlay() {
    if (_playing) {
      _stopPlayback(notify: true);
      return;
    }
    final n = _narration;
    if (n == null) return;
    final run = _narrationRun;
    setState(() {
      _playing = true;
      _elapsed = 0;
    });
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _elapsed < _total) setState(() => _elapsed++);
    });
    _player.speak(
      n.text,
      lang: _lang,
      onDone: () {
        if (!mounted || run != _narrationRun || !_playing) return;
        _ticker?.cancel();
        setState(() {
          _playing = false;
          _elapsed = _total;
        });
      },
    );
  }

  void _stopPlayback({bool notify = false}) {
    _ticker?.cancel();
    if (_playing) unawaited(_player.stop());
    if (notify) {
      setState(() {
        _playing = false;
        _elapsed = 0;
      });
    } else {
      _playing = false;
      _elapsed = 0;
    }
  }

  // ---- wrong match ----------------------------------------------------------

  Future<void> _wrongMatch() async {
    final ctx = _ctx;
    if (ctx == null) return;
    final answer = await showWrongMatchSheet(context, candidates: ctx.candidates);
    if (answer == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    try {
      await context.read<SnapService>().reportWrongMatch(
        placeId: _selected?.placeId ?? ctx.place?.id ?? '',
        matchedSubElementId: _result?.subElement?.id ?? _selected?.id,
        userNote: answer.toUserNote(),
        narrationId: _narration?.id,
      );
      messenger.showSnackBar(SnackBar(content: Text(l10n.snap_wrongThanks)));
    } catch (e) {
      debugPrint('Snap correction: $e');
      messenger.showSnackBar(SnackBar(content: Text(l10n.snap_wrongFailed)));
    }
  }

  // ---- UI -------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final ctx = _ctx;
    return Scaffold(
      backgroundColor: AppColors.white,
      body: Stack(
        children: [
          Positioned(top: 0, left: 0, right: 0, height: snapPhotoHeight, child: _photoArea(ctx)),
          Positioned(top: snapSheetTop, left: 0, right: 0, bottom: 0, child: _sheet(ctx)),
          if (ctx != null && ctx.place != null)
            PositionedDirectional(
              top: top + 16,
              start: 16,
              end: 70,
              child: Align(alignment: AlignmentDirectional.centerStart, child: _gpsPill(ctx)),
            ),
          PositionedDirectional(
            top: top + 14,
            end: 16,
            child: CircleIconButton(
              key: const ValueKey('snapClose'),
              icon: Icons.close_rounded,
              size: 38,
              iconSize: 20,
              semanticLabel: context.l10n.snap_close,
              onPressed: _close,
            ),
          ),
        ],
      ),
    );
  }

  Widget _gpsPill(SnapContext ctx) {
    final l10n = context.l10n;
    final place = ctx.place!;
    final d = ctx.distanceMeters;
    final label = d == null ? place.nameEn : (ctx.simulated ? l10n.snap_gpsPillSimulated : l10n.snap_gpsPill)(place.nameEn, formatDistance(l10n, d));
    return GestureDetector(
      key: const ValueKey('snapGpsPill'),
      onTap: _openMap,
      child: Pill(label, icon: Icons.edit_location_alt_outlined, background: AppColors.white, foreground: AppColors.nileNavy),
    );
  }

  Widget _photoArea(SnapContext? ctx) {
    final match = _result?.isMatch == true ? _result! : null;
    final photo = _photo;
    final canCapture = ctx?.status == SnapContextStatus.ready;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (photo != null)
          Image.memory(photo, key: const ValueKey('snapPhoto'), fit: BoxFit.cover, gaplessPlayback: true)
        else ...[
          PosterArt(key: const ValueKey('snapArt'), style: snapArtFor(ctx?.place)),
          // Keeps the gold buttons readable over the gold columns.
          if (canCapture) ColoredBox(color: AppColors.nileNavy.withValues(alpha: 0.35)),
        ],
        const ViewfinderCorners(),
        if (photo == null && canCapture)
          Positioned(
            top: 180,
            left: 0,
            right: 0,
            child: Column(
              children: [
                AppButton(
                  context.l10n.snap_takePhoto,
                  key: const ValueKey('snapTakePhoto'),
                  icon: Icons.photo_camera_outlined,
                  expand: false,
                  size: AppButtonSize.medium,
                  onPressed: () => _pick(camera: true),
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  context.l10n.snap_chooseGallery,
                  key: const ValueKey('snapGallery'),
                  icon: Icons.photo_library_outlined,
                  expand: false,
                  size: AppButtonSize.medium,
                  variant: AppButtonVariant.white,
                  onPressed: () => _pick(camera: false),
                ),
              ],
            ),
          ),
        if (match != null)
          Positioned(
            top: 236,
            left: 0,
            right: 0,
            child: Center(
              child: Pill(
                context.l10n.snap_matchChip(match.subElement!.nameEn, (match.confidence * 100).round()),
                key: const ValueKey('snapMatchChip'),
                background: AppColors.nileNavy,
                foreground: AppColors.sunGold,
              ),
            ),
          ),
      ],
    );
  }

  Widget _sheet(SnapContext? ctx) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadiusDirectional.vertical(top: Radius.circular(AppRadius.sheet)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.fromSTEB(20, 12, 20, AppSpacing.lg + bottom),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [const SheetHandle(), const SizedBox(height: 12), ..._sheetContent(ctx)],
        ),
      ),
    );
  }

  List<Widget> _sheetContent(SnapContext? ctx) {
    final l10n = context.l10n;
    if (_ctxError != null) return [ErrorView(error: _ctxError, onRetry: _resolve)];
    if (ctx == null) return const [SizedBox(height: 160, child: LoadingView())];
    final mapButton = AppButton(l10n.snap_openMap, key: const ValueKey('snapOpenMap'), expand: false, onPressed: _openMap);
    switch (ctx.status) {
      case SnapContextStatus.needsLocation:
        return [EmptyState(message: l10n.snap_needsLocation, icon: Icons.location_searching_rounded, action: mapButton)];
      case SnapContextStatus.empty:
        return [EmptyState(message: l10n.snap_nothingHere, icon: Icons.photo_camera_outlined, action: mapButton)];
      case SnapContextStatus.ready:
        break;
    }
    if (_photo == null && _selected == null) {
      return [
        _titleRow(l10n.snap_title),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.snap_captureHint, style: AppTextStyles.body(context.lang, size: 14, color: AppColors.inkMuted, height: 1.4)),
        const SizedBox(height: AppSpacing.lg),
        Text(
          AppTextStyles.upper(context.lang, l10n.snap_thingsHere),
          key: const ValueKey('snapThingsHere'),
          style: AppTextStyles.label(context.lang),
        ),
        const SizedBox(height: AppSpacing.sm),
        _candidateChips(ctx),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.snap_thingsHereHint, style: AppTextStyles.body(context.lang, size: 12, color: AppColors.inkMuted)),
        const SizedBox(height: AppSpacing.lg),
        Text(AppTextStyles.upper(context.lang, l10n.snap_howTitle), style: AppTextStyles.label(context.lang)),
        const SizedBox(height: 12),
        Row(
          key: const ValueKey('snapHowItWorks'),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _step(Icons.photo_camera_outlined, l10n.snap_step1)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: _step(Icons.auto_awesome_outlined, l10n.snap_step2)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: _step(Icons.headphones_rounded, l10n.snap_step3)),
          ],
        ),
      ];
    }
    if (_identifying && _result == null) {
      return [
        _titleRow(l10n.snap_isThis),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.lapisBlue)),
            const SizedBox(width: AppSpacing.sm),
            Text(
              l10n.snap_identifying,
              style: AppTextStyles.body(context.lang, size: 13, weight: FontWeight.w600, color: AppColors.inkMuted),
            ),
          ],
        ),
      ];
    }
    return _resultContent(ctx);
  }

  /// One "how it works" step: a sky-tint circle with an icon, and a caption.
  Widget _step(IconData icon, String text) => Column(
    children: [
      Container(
        width: 48,
        height: 48,
        decoration: const BoxDecoration(color: AppColors.skyTint, shape: BoxShape.circle),
        child: Icon(icon, size: 22, color: AppColors.lapisBlue),
      ),
      const SizedBox(height: AppSpacing.sm),
      Text(
        text,
        textAlign: TextAlign.center,
        style: AppTextStyles.body(context.lang, size: 12, weight: FontWeight.w700, color: AppColors.nileNavy, height: 1.3),
      ),
    ],
  );

  /// The candidates as chips; tapping one picks it (no identify call).
  Widget _candidateChips(SnapContext ctx) => Wrap(
    spacing: AppSpacing.chipGap,
    runSpacing: AppSpacing.chipGap,
    children: [
      for (final c in ctx.candidates) TagChip(key: ValueKey('snapChip_${c.id}'), label: c.nameEn, selected: c == _selected, onTap: () => _select(c)),
    ],
  );

  Widget _titleRow(String title) => Row(
    children: [
      Expanded(
        child: Text(
          AppTextStyles.upper(context.lang, title),
          key: const ValueKey('snapTitle'),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.headline(context.lang, size: 28, color: AppColors.nileNavy),
        ),
      ),
      const SizedBox(width: AppSpacing.sm),
      Pill(context.l10n.snap_aiPill, background: AppColors.skyTint, foreground: AppColors.lapisBlue),
    ],
  );

  Widget _note(String text, {Key? key}) => Padding(
    padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
    child: Text(
      text,
      key: key,
      style: AppTextStyles.body(context.lang, size: 12, weight: FontWeight.w600, color: AppColors.inkMuted, height: 1.35),
    ),
  );

  List<Widget> _resultContent(SnapContext ctx) {
    final l10n = context.l10n;
    final outcome = _result?.outcome;
    final narration = _narration;
    final fallbackNote = switch (narration?.fallback) {
      NarrationFallback.limit => l10n.snap_fallbackLimit,
      NarrationFallback.aiFailed => l10n.snap_fallbackFailed,
      NarrationFallback.noFacts => l10n.snap_noFacts,
      null => null,
    };
    final noVoice = narration != null && narration.text.isNotEmpty && _hasVoice == false;
    // Until the visitor picks something: say why there is no match and how
    // to clarify (chips, hint, or another photo).
    final identifyMessage = _selected != null
        ? null
        : switch (outcome) {
            IdentifyOutcome.limit => l10n.snap_identifyLimit,
            IdentifyOutcome.failed => l10n.snap_identifyFailed,
            IdentifyOutcome.unsure => l10n.snap_unsure,
            IdentifyOutcome.none => switch (_result?.reason) {
              NoMatchReason.notMonument => l10n.snap_noneNotMonument,
              NoMatchReason.unclearPhoto => l10n.snap_noneUnclear,
              NoMatchReason.otherMonument => l10n.snap_noneOther,
              null => l10n.snap_noneGeneric,
            },
            IdentifyOutcome.match || null => null,
          };
    return [
      _titleRow(_selected?.nameEn ?? l10n.snap_isThis),
      if (identifyMessage != null)
        Padding(
          padding: const EdgeInsetsDirectional.only(top: AppSpacing.sm),
          child: InfoBanner(
            key: const ValueKey('snapIdentifyNote'),
            text: identifyMessage,
            icon: Icons.help_outline_rounded,
            actionLabel: l10n.snap_tryAnother,
            onAction: () => setState(_resetCapture),
          ),
        ),
      const SizedBox(height: AppSpacing.sm),
      _candidateChips(ctx),
      // The hint and "wrong match" are about a photo: not shown without one.
      if (_photo != null) ...[
        const SizedBox(height: 12),
        PillTextField(
          key: const ValueKey('snapHint'),
          hint: l10n.snap_hintField,
          actionLabel: l10n.snap_mic,
          controller: _hint,
          onSubmitted: (t) {
            if (t.trim().isNotEmpty) _identify(hint: t);
          },
          onAction: _mic,
        ),
      ],
      const SizedBox(height: AppSpacing.md),
      NarrationPlayerRow(playing: _playing, elapsed: _elapsed, total: _total, onToggle: _canPlay && !_narrationLoading ? _togglePlay : null),
      if (fallbackNote != null && !noVoice) _note(fallbackNote, key: const ValueKey('snapFallbackNote')),
      if (noVoice) ...[
        const SizedBox(height: 12),
        AppCard(
          key: const ValueKey('snapTextCard'),
          tone: AppCardTone.soft,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                [_lang == 'ar' ? l10n.snap_noVoiceAr : l10n.snap_noVoiceEn, ?fallbackNote].join(' '),
                style: AppTextStyles.body(context.lang, size: 12, weight: FontWeight.w600, color: AppColors.inkMuted, height: 1.35),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (_lang == 'ar')
                ArabicText(narration.text, size: 15, color: AppColors.ink, height: 1.6)
              else
                Text(narration.text, style: AppTextStyles.body(context.lang, size: 15, color: AppColors.ink, height: 1.55)),
            ],
          ),
        ),
      ],
      const SizedBox(height: 14),
      Row(
        children: [
          TagChip(
            key: const ValueKey('snapShort'),
            label: l10n.snap_short,
            tone: TagChipTone.navy,
            whiteTextWhenNavy: true,
            selected: _depth == NarrationDepth.short,
            onTap: () => _setDepth(NarrationDepth.short),
          ),
          const SizedBox(width: AppSpacing.chipGap),
          TagChip(
            key: const ValueKey('snapDeep'),
            label: l10n.snap_deep,
            tone: TagChipTone.navy,
            whiteTextWhenNavy: true,
            selected: _depth == NarrationDepth.deep,
            onTap: () => _setDepth(NarrationDepth.deep),
          ),
          const Spacer(),
          TagChip(
            key: const ValueKey('snapLangEn'),
            label: l10n.snap_langEn,
            tone: TagChipTone.navy,
            whiteTextWhenNavy: true,
            selected: _lang == 'en',
            onTap: () => _setLang('en'),
          ),
          const SizedBox(width: AppSpacing.chipGap),
          TagChip(
            key: const ValueKey('snapLangAr'),
            label: l10n.snap_langAr,
            tone: TagChipTone.navy,
            whiteTextWhenNavy: true,
            selected: _lang == 'ar',
            onTap: () => _setLang('ar'),
          ),
        ],
      ),
      if (_photo != null) ...[
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: InkWell(
            key: const ValueKey('snapWrong'),
            onTap: _wrongMatch,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: Text(
                l10n.snap_wrongMatch,
                style: AppTextStyles.body(context.lang, size: 12, weight: FontWeight.w600, color: AppColors.lapisBlue),
              ),
            ),
          ),
        ),
      ],
    ];
  }
}
