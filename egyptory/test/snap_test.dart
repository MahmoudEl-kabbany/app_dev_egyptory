import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/config/app_config.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/firestore/firestore_paths.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/core/services/gemini_client.dart';
import 'package:egyptory/core/services/local_cache.dart';
import 'package:egyptory/core/services/location_service.dart';
import 'package:egyptory/core/state/session_state.dart';
import 'package:egyptory/core/widgets/widgets.dart';
import 'package:egyptory/features/explore/data/places_repository.dart';
import 'package:egyptory/features/snap/gemini_snap_service.dart';
import 'package:egyptory/features/snap/screens/snap_location_screen.dart';
import 'package:egyptory/features/snap/screens/snap_screen.dart';
import 'package:egyptory/features/snap/search_normalize.dart';
import 'package:egyptory/features/snap/snap_context.dart';
import 'package:egyptory/features/snap/snap_devices.dart';
import 'package:egyptory/features/snap/snap_service.dart';
import 'package:egyptory/features/snap/widgets/snap_widgets.dart';
import 'package:egyptory/l10n/app_localizations.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_ai/firebase_ai.dart' show Schema;
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

// ---- data -------------------------------------------------------------------

const karnakPoint = LatLng(25.7188, 32.6573);

const karnak = Place(
  id: 'luxor-karnak',
  cityId: 'luxor',
  nameEn: 'Karnak Temple',
  nameAr: 'معبد الكرنك',
  location: GeoPoint(25.7188, 32.6573),
);
const luxorTemple = Place(
  id: 'luxor-temple',
  cityId: 'luxor',
  nameEn: 'Luxor Temple',
  nameAr: 'معبد الأقصر',
  location: GeoPoint(25.6995, 32.6390),
);
const souk = Place(
  id: 'luxor-souk',
  cityId: 'luxor',
  nameEn: 'Luxor souk',
  nameAr: 'سوق الأقصر',
  location: GeoPoint(25.6980, 32.6420),
);

const hall = SubElement(
  id: 'great-hypostyle-hall',
  placeId: 'luxor-karnak',
  nameEn: 'Great Hypostyle Hall',
  nameAr: 'صالة الأعمدة الكبرى',
  hintKeywords: ['134 sandstone columns'],
  factCard: FactCard(bulletsEn: ['Has 134 columns.', 'Built under Seti I.'], bulletsAr: ['تضم 134 عموداً.', 'بُنيت في عهد سيتي الأول.']),
);
const lake = SubElement(
  id: 'sacred-lake',
  placeId: 'luxor-karnak',
  nameEn: 'Sacred Lake',
  nameAr: 'البحيرة المقدسة',
  factCard: FactCard(bulletsEn: ['Used for purification.'], bulletsAr: ['استُخدمت للتطهير.']),
);
const obelisk = SubElement(
  id: 'hatshepsut-obelisk',
  placeId: 'luxor-karnak',
  nameEn: 'Obelisk of Hatshepsut',
  nameAr: 'مسلة حتشبسوت',
  factCard: FactCard(bulletsEn: ['Erected by Hatshepsut.'], bulletsAr: ['أقامتها حتشبسوت.']),
);
const avenue = SubElement(
  id: 'avenue-of-sphinxes',
  placeId: 'luxor-temple',
  nameEn: 'Avenue of Sphinxes',
  nameAr: 'طريق الكباش',
  factCard: FactCard(bulletsEn: ['About 2.7 km long.'], bulletsAr: ['طوله نحو 2.7 كم.']),
);

/// ~[meters] north of [p].
LatLng north(LatLng p, double meters) => const Distance().offset(p, meters, 0);

Future<Db> seededDb() async {
  final db = Db(FakeFirebaseFirestore());
  await db.raw.collection(Col.cities).doc('luxor').set({'nameEn': 'Luxor', 'nameAr': 'الأقصر', 'order': 1});
  for (final p in [karnak, luxorTemple, souk]) {
    await db.place(p.id).set(p);
  }
  for (final s in [hall, lake, obelisk, avenue]) {
    await db.subElements(s.placeId).doc(s.id).set(s);
  }
  return db;
}

// ---- fakes ------------------------------------------------------------------

class FakeGemini extends GeminiClient {
  Future<Map<String, dynamic>> Function(String prompt) onJson = (_) async => {'subElementId': 'none', 'confidence': 0};
  Future<String> Function(String prompt) onText =
      (p) async => p.contains('Language: Arabic') ? 'سرد عربي عن المكان.' : 'An English narration about it.';

  int jsonCalls = 0;
  int textCalls = 0;
  final prompts = <String>[];

  @override
  Future<Map<String, dynamic>> json(
    String prompt, {
    required Schema schema,
    String? system,
    double temperature = 0.2,
    List<({Uint8List bytes, String mimeType})> images = const [],
  }) {
    jsonCalls++;
    prompts.add(prompt);
    return onJson(prompt);
  }

  @override
  Future<String> text(String prompt, {String? system, double temperature = AppConfig.narrationTemperature}) {
    textCalls++;
    prompts.add(prompt);
    return onText(prompt);
  }
}

class FakeLocation extends LocationService {
  FakeLocation([this.real]);

  LatLng? real;

  /// What the device read last (Snap fills it when it opens).
  LatLng? known;

  /// When set, [current] waits for it: a slow GPS.
  Completer<void>? slow;

  @override
  LatLng? get lastKnown => known;

  @override
  Future<LatLng?> current() async {
    await slow?.future;
    return real;
  }
}

class FakePlayer extends NarrationPlayer {
  FakePlayer({this.voices = const {'en', 'ar'}});

  final Set<String> voices;
  final spoken = <String>[];

  @override
  Future<bool> hasVoice(String lang) async => voices.contains(lang);

  @override
  Future<void> speak(String text, {required String lang, VoidCallback? onDone}) async {
    spoken.add('$lang:$text');
    onDone?.call();
  }

  @override
  Future<void> stop() async {}
}

class FakeDevices extends SnapDevices {
  /// A valid 1x1 PNG.
  Uint8List? photo = base64Decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==');

  @override
  Future<Uint8List?> pickPhoto({required bool camera}) async => photo;

  @override
  Future<String?> listenOnce() async => null;
}

// ---- harness ----------------------------------------------------------------

class Harness {
  Harness({required this.db, LatLng? real, Set<String> voices = const {'en', 'ar'}})
      : location = FakeLocation(real),
        player = FakePlayer(voices: voices) {
    service = GeminiSnapService(gemini: gemini, db: db, cache: cache, uid: () => 'u1', now: () => DateTime(2026, 12, 7));
  }

  final Db db;
  final gemini = FakeGemini();
  final cache = MemoryLocalCache();
  final sim = SimulatedLocation();
  final FakeLocation location;
  final FakePlayer player;
  final devices = FakeDevices();
  late final GeminiSnapService service;
  late final places = PlacesRepository(db);

  Future<int> usageCount() async =>
      ((await db.aiUsage.doc(DocIds.aiUsage('u1', DateTime(2026, 12, 7))).get()).data()?['count'] as num?)?.toInt() ?? 0;

  Widget app(String initialLocation, {bool tiles = false}) {
    final router = GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(path: '/explore', builder: (_, _) => const Scaffold(body: Text('EXPLORE'))),
        GoRoute(path: '/snap', builder: (_, s) => SnapScreen(placeId: s.uri.queryParameters['placeId'])),
        GoRoute(
          path: '/snap/location',
          builder: (_, _) => SnapLocationScreen(showTiles: tiles, walkDuration: const Duration(seconds: 2)),
        ),
      ],
    );
    return MultiProvider(
      providers: [
        Provider<Db>.value(value: db),
        Provider<LocalCache>.value(value: cache),
        ChangeNotifierProvider<SessionState>(
          create: (_) => SessionState(auth: MockFirebaseAuth(signedIn: true, mockUser: MockUser(uid: 'u1')), db: db),
        ),
        ChangeNotifierProvider<LocationService>.value(value: location),
        ChangeNotifierProvider<SimulatedLocation>.value(value: sim),
        Provider<PlacesRepository>.value(value: places),
        Provider<SnapService>.value(value: service),
        Provider<NarrationPlayer>.value(value: player),
        Provider<SnapDevices>.value(value: devices),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    );
  }
}

Future<void> pumpApp(WidgetTester tester, Harness h, String location) async {
  tester.view.physicalSize = const Size(390, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(h.app(location));
  await tester.pumpAndSettle();
}

Future<void> takePhoto(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('snapGallery')));
  await tester.pumpAndSettle();
}

final en = lookupAppLocalizations(const Locale('en'));

String? titleText(WidgetTester tester) => tester.widget<Text>(find.byKey(const ValueKey('snapTitle'))).data;

bool chipSelected(WidgetTester tester, String id) => tester.widget<TagChip>(find.byKey(ValueKey('snapChip_$id'))).selected;

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  // ---- service ---------------------------------------------------------------

  group('identify', () {
    late Harness h;
    setUp(() async => h = Harness(db: await seededDb()));
    final photo = Uint8List.fromList([1, 2, 3]);

    test('high confidence is a match', () async {
      h.gemini.onJson = (_) async => {'subElementId': 'great-hypostyle-hall', 'confidence': 0.86};
      final r = await h.service.identify(image: photo, candidates: [hall, lake, obelisk]);
      expect(r.outcome, IdentifyOutcome.match);
      expect(r.subElement, hall);
      expect(r.confidence, closeTo(0.86, 1e-9));
      expect(h.gemini.prompts.single, contains('great-hypostyle-hall'));
      expect(h.gemini.prompts.single, contains('134 sandstone columns'));
    });

    test('confidence below 0.6 is unsure', () async {
      h.gemini.onJson = (_) async => {'subElementId': 'sacred-lake', 'confidence': 0.4};
      final r = await h.service.identify(image: photo, candidates: [hall, lake]);
      expect(r.outcome, IdentifyOutcome.unsure);
      expect(r.isMatch, isFalse);
    });

    test("'none' and an id outside the list are none", () async {
      h.gemini.onJson = (_) async => {'subElementId': 'none', 'confidence': 0.9};
      expect((await h.service.identify(image: photo, candidates: [hall])).outcome, IdentifyOutcome.none);
      h.gemini.onJson = (_) async => {'subElementId': 'pyramid-of-khufu', 'confidence': 0.99};
      final r = await h.service.identify(image: photo, candidates: [hall]);
      expect(r.outcome, IdentifyOutcome.none);
      expect(r.subElement, isNull);
    });

    test("'none' carries the model's reason from the fixed list; a made-up reason is dropped", () async {
      h.gemini.onJson = (_) async => {'subElementId': 'none', 'confidence': 0.9, 'photo': 'not_a_monument'};
      expect((await h.service.identify(image: photo, candidates: [hall])).reason, NoMatchReason.notMonument);
      h.gemini.onJson = (_) async => {'subElementId': 'none', 'confidence': 0.9, 'photo': 'a cat'};
      expect((await h.service.identify(image: photo, candidates: [hall])).reason, isNull);
      // An id outside the list is our own check, not the model's reason.
      h.gemini.onJson = (_) async => {'subElementId': 'pyramid-of-khufu', 'confidence': 0.9, 'photo': 'other_monument'};
      expect((await h.service.identify(image: photo, candidates: [hall])).reason, isNull);
    });

    test('a failed call and a timeout are failed', () async {
      h.gemini.onJson = (_) async => throw Exception('boom');
      expect((await h.service.identify(image: photo, candidates: [hall])).outcome, IdentifyOutcome.failed);

      final slow = GeminiSnapService(
        gemini: h.gemini..onJson = (_) => Completer<Map<String, dynamic>>().future,
        db: h.db,
        cache: h.cache,
        uid: () => 'u1',
        identifyTimeout: const Duration(milliseconds: 20),
      );
      expect((await slow.identify(image: photo, candidates: [hall])).outcome, IdentifyOutcome.failed);
    });

    test('a hint goes into the prompt', () async {
      await h.service.identify(image: photo, candidates: [hall], hint: 'Hathor columns');
      expect(h.gemini.prompts.single, contains('Hathor columns'));
    });
  });

  group('narrate', () {
    late Harness h;
    setUp(() async => h = Harness(db: await seededDb()));

    test('generates from the fact card only and caches it locally and in Firestore', () async {
      final n = await h.service.narrate(subElement: hall, lang: 'en', depth: NarrationDepth.short);
      expect(n.source, NarrationSource.generated);
      expect(n.text, 'An English narration about it.');
      final prompt = h.gemini.prompts.single;
      expect(prompt, contains('Use only these facts.'));
      expect(prompt, contains('- Has 134 columns.'));
      expect(prompt, isNot(contains('تضم')));
      final id = DocIds.narration('great-hypostyle-hall', 'en', 'short');
      expect(h.cache.getMap(LocalCache.narrationsBox, id)?['factsHash'], factsHash(hall.factCard.bulletsEn));
      final doc = (await h.db.raw.collection(Col.narrations).doc(id).get()).data()!;
      expect(doc['reviewed'], false);
      expect(doc['factsHash'], factsHash(hall.factCard.bulletsEn));
      expect(doc['text'], 'An English narration about it.');
    });

    test('Arabic uses the Arabic bullets', () async {
      final n = await h.service.narrate(subElement: hall, lang: 'ar', depth: NarrationDepth.deep);
      expect(n.text, 'سرد عربي عن المكان.');
      final prompt = h.gemini.prompts.single;
      expect(prompt, contains('- تضم 134 عموداً.'));
      expect(prompt, contains('Language: Arabic'));
      expect(prompt, isNot(contains('Has 134 columns')));
      expect(prompt, contains('Go deeper'));
    });

    test('a local cache hit makes no Gemini call', () async {
      final id = DocIds.narration(hall.id, 'en', 'short');
      await h.cache.put(LocalCache.narrationsBox, id, {'text': 'Cached.', 'factsHash': factsHash(hall.factCard.bulletsEn)});
      final n = await h.service.narrate(subElement: hall, lang: 'en', depth: NarrationDepth.short);
      expect(n.source, NarrationSource.localCache);
      expect(n.text, 'Cached.');
      expect(h.gemini.textCalls, 0);
      expect(await h.usageCount(), 0);
    });

    test('a Firestore hit makes no Gemini call and fills the local cache', () async {
      final id = DocIds.narration(hall.id, 'en', 'short');
      await h.db.raw.collection(Col.narrations).doc(id).set({'text': 'Shared.', 'factsHash': factsHash(hall.factCard.bulletsEn), 'reviewed': false});
      final n = await h.service.narrate(subElement: hall, lang: 'en', depth: NarrationDepth.short);
      expect(n.source, NarrationSource.firestore);
      expect(n.text, 'Shared.');
      expect(h.gemini.textCalls, 0);
      expect(h.cache.getMap(LocalCache.narrationsBox, id)?['text'], 'Shared.');
    });

    test('a stale factsHash regenerates', () async {
      final id = DocIds.narration(hall.id, 'en', 'short');
      await h.cache.put(LocalCache.narrationsBox, id, {'text': 'Old.', 'factsHash': 'stale'});
      await h.db.raw.collection(Col.narrations).doc(id).set({'text': 'Old.', 'factsHash': 'stale', 'reviewed': false});
      final n = await h.service.narrate(subElement: hall, lang: 'en', depth: NarrationDepth.short);
      expect(n.source, NarrationSource.generated);
      expect(n.text, 'An English narration about it.');
      expect(h.gemini.textCalls, 1);
      expect(h.cache.getMap(LocalCache.narrationsBox, id)?['text'], 'An English narration about it.');
    });

    test('a Gemini failure falls back to the bullets', () async {
      h.gemini.onText = (_) async => throw Exception('down');
      final n = await h.service.narrate(subElement: hall, lang: 'en', depth: NarrationDepth.short);
      expect(n.fallback, NarrationFallback.aiFailed);
      expect(n.text, 'Has 134 columns. Built under Seti I.');
    });
  });

  group('daily limit', () {
    late Harness h;
    setUp(() async => h = Harness(db: await seededDb()));

    test('the counter goes up only on Gemini calls', () async {
      await h.service.narrate(subElement: hall, lang: 'en', depth: NarrationDepth.short); // generated: 1
      await h.service.narrate(subElement: hall, lang: 'en', depth: NarrationDepth.short); // cache hit
      expect(await h.usageCount(), 1);
      await h.service.identify(image: Uint8List(3), candidates: [hall]); // 2
      expect(await h.usageCount(), 2);
      expect(h.gemini.textCalls + h.gemini.jsonCalls, 2);
    });

    test('at the limit: no Gemini call, identify says limit, narration is the bullets', () async {
      await h.db.aiUsage.doc(DocIds.aiUsage('u1', DateTime(2026, 12, 7))).set({'count': AppConfig.dailySnapLimit});
      final r = await h.service.identify(image: Uint8List(3), candidates: [hall]);
      expect(r.outcome, IdentifyOutcome.limit);
      final n = await h.service.narrate(subElement: lake, lang: 'ar', depth: NarrationDepth.short);
      expect(n.fallback, NarrationFallback.limit);
      expect(n.text, 'استُخدمت للتطهير.');
      expect(h.gemini.jsonCalls + h.gemini.textCalls, 0);
      expect(await h.usageCount(), AppConfig.dailySnapLimit);
    });
  });

  group('position', () {
    test('a simulated position overrides LocationService; clearing it restores the real one', () async {
      final sim = SimulatedLocation();
      final loc = FakeLocation(const LatLng(30.0, 31.0));
      expect((await currentSnapPosition(sim, loc)).position, const LatLng(30.0, 31.0));
      sim.set(karnakPoint);
      final p = await currentSnapPosition(sim, loc);
      expect(p.position, karnakPoint);
      expect(p.simulated, isTrue);
      sim.clear();
      final back = await currentSnapPosition(sim, loc);
      expect(back.position, const LatLng(30.0, 31.0));
      expect(back.simulated, isFalse);
    });

    test('near Karnak the candidates are Karnak\'s sub-elements', () async {
      final ctx = await resolveSnapContext(places: PlacesRepository(await seededDb()), position: north(karnakPoint, 100));
      expect(ctx.status, SnapContextStatus.ready);
      expect(ctx.place?.id, 'luxor-karnak');
      expect(ctx.candidates.map((c) => c.id).toSet(), {'great-hypostyle-hall', 'sacred-lake', 'hatshepsut-obelisk'});
    });

    test('search folds case and diacritics in English and Arabic', () {
      expect(searchMatches('Karnak Temple', 'KARNÁK'), isTrue);
      expect(searchMatches('معبد الكرنك', 'مَعبد الكَرنك'), isTrue);
      expect(searchMatches('Khan el-Khalili', 'el khalili'), isTrue);
      expect(searchMatches('Luxor Temple', 'karnak'), isFalse);
    });
  });

  // ---- Snap screen ---------------------------------------------------------

  group('Snap screen', () {
    testWidgets('a confident match: chip on the photo, the name as title, the matched chip gold', (tester) async {
      final h = Harness(db: await seededDb());
      h.gemini.onJson = (_) async => {'subElementId': 'great-hypostyle-hall', 'confidence': 0.86};
      await pumpApp(tester, h, '/snap?placeId=luxor-karnak');
      await takePhoto(tester);
      expect(find.text('Great Hypostyle Hall? 86%'), findsOneWidget);
      expect(titleText(tester), 'GREAT HYPOSTYLE HALL');
      expect(chipSelected(tester, 'great-hypostyle-hall'), isTrue);
      expect(chipSelected(tester, 'sacred-lake'), isFalse);
      expect(find.byKey(const ValueKey('snapChip_hatshepsut-obelisk')), findsOneWidget);
      expect(find.text('AI · from curated notes'), findsOneWidget);
    });

    testWidgets('low confidence asks "Is this...?" with every candidate', (tester) async {
      final h = Harness(db: await seededDb());
      h.gemini.onJson = (_) async => {'subElementId': 'great-hypostyle-hall', 'confidence': 0.4};
      await pumpApp(tester, h, '/snap?placeId=luxor-karnak');
      await takePhoto(tester);
      expect(titleText(tester), 'IS THIS...?');
      expect(find.byKey(const ValueKey('snapMatchChip')), findsNothing);
      for (final id in ['great-hypostyle-hall', 'sacred-lake', 'hatshepsut-obelisk']) {
        expect(chipSelected(tester, id), isFalse);
      }
    });

    testWidgets('a Gemini failure still shows the chips', (tester) async {
      final h = Harness(db: await seededDb());
      h.gemini.onJson = (_) async => throw Exception('down');
      await pumpApp(tester, h, '/snap?placeId=luxor-karnak');
      await takePhoto(tester);
      expect(titleText(tester), 'IS THIS...?');
      expect(find.byKey(const ValueKey('snapChip_sacred-lake')), findsOneWidget);
      expect(find.byKey(const ValueKey('snapIdentifyNote')), findsOneWidget);
    });

    testWidgets('not a monument: says so, offers the chips and another photo', (tester) async {
      final h = Harness(db: await seededDb());
      h.gemini.onJson = (_) async => {'subElementId': 'none', 'confidence': 0.95, 'photo': 'not_a_monument'};
      await pumpApp(tester, h, '/snap?placeId=luxor-karnak');
      await takePhoto(tester);
      final note = find.byKey(const ValueKey('snapIdentifyNote'));
      expect(tester.widget<InfoBanner>(note).text, en.snap_noneNotMonument);
      expect(find.byKey(const ValueKey('snapChip_sacred-lake')), findsOneWidget);

      await tester.tap(find.text(en.snap_tryAnother));
      await tester.pumpAndSettle();
      expect(note, findsNothing);
      expect(find.byKey(const ValueKey('snapGallery')), findsOneWidget);
    });

    testWidgets('each reason has its own message; picking a chip hides it', (tester) async {
      final h = Harness(db: await seededDb());
      h.gemini.onJson = (_) async => {'subElementId': 'none', 'confidence': 0.9, 'photo': 'unclear_photo'};
      await pumpApp(tester, h, '/snap?placeId=luxor-karnak');
      await takePhoto(tester);
      final note = find.byKey(const ValueKey('snapIdentifyNote'));
      expect(tester.widget<InfoBanner>(note).text, en.snap_noneUnclear);
      await tester.tap(find.byKey(const ValueKey('snapChip_sacred-lake')));
      await tester.pumpAndSettle();
      expect(note, findsNothing);
    });

    testWidgets('before a photo: the poster art, what can be snapped here, and how it works', (tester) async {
      final h = Harness(db: await seededDb());
      await pumpApp(tester, h, '/snap?placeId=luxor-karnak');
      expect(tester.widget<PosterArt>(find.byKey(const ValueKey('snapArt'))).style, PosterArtStyle.temple);
      expect(find.text('THINGS TO SNAP HERE'), findsOneWidget);
      for (final id in ['great-hypostyle-hall', 'sacred-lake', 'hatshepsut-obelisk']) {
        expect(find.byKey(ValueKey('snapChip_$id')), findsOneWidget);
      }
      expect(find.byKey(const ValueKey('snapHowItWorks')), findsOneWidget);
    });

    testWidgets('a chip before a photo plays its narration; no hint or "wrong match" without a photo', (tester) async {
      final h = Harness(db: await seededDb());
      await pumpApp(tester, h, '/snap?placeId=luxor-karnak');
      await tester.tap(find.byKey(const ValueKey('snapChip_sacred-lake')));
      await tester.pumpAndSettle();
      expect(h.gemini.jsonCalls, 0);
      expect(titleText(tester), 'SACRED LAKE');
      expect(find.byKey(const ValueKey('snapHint')), findsNothing);
      expect(find.byKey(const ValueKey('snapWrong')), findsNothing);
      expect(find.byKey(const ValueKey('snapGallery')), findsOneWidget, reason: 'a photo can still be taken');
      await tester.tap(find.byKey(const ValueKey('snapPlay')));
      await tester.pumpAndSettle();
      expect(h.player.spoken, ['en:An English narration about it.']);
    });

    test('Cairo and Giza get the pyramids art, other places the temple', () {
      const cairo = Place(id: 'c', cityId: 'cairo', nameEn: 'C', nameAr: 'C', location: GeoPoint(0, 0));
      const luxor = Place(id: 'l', cityId: 'luxor', nameEn: 'L', nameAr: 'L', location: GeoPoint(0, 0));
      expect(snapArtFor(cairo), PosterArtStyle.pyramids);
      expect(snapArtFor(luxor), PosterArtStyle.temple);
      expect(snapArtFor(null), PosterArtStyle.temple);
    });

    testWidgets('tapping a chip picks it without an identify call', (tester) async {
      final h = Harness(db: await seededDb());
      await pumpApp(tester, h, '/snap?placeId=luxor-karnak');
      await takePhoto(tester);
      expect(h.gemini.jsonCalls, 1);
      await tester.tap(find.byKey(const ValueKey('snapChip_sacred-lake')));
      await tester.pumpAndSettle();
      expect(h.gemini.jsonCalls, 1);
      expect(titleText(tester), 'SACRED LAKE');
      expect(chipSelected(tester, 'sacred-lake'), isTrue);
      await tester.tap(find.byKey(const ValueKey('snapPlay')));
      await tester.pumpAndSettle();
      expect(h.player.spoken, ['en:An English narration about it.']);
    });

    testWidgets('at the limit: no Gemini call, chips work, narration is the bullets with a note', (tester) async {
      final h = Harness(db: await seededDb());
      await h.db.aiUsage.doc(DocIds.aiUsage('u1', DateTime(2026, 12, 7))).set({'count': AppConfig.dailySnapLimit});
      await pumpApp(tester, h, '/snap?placeId=luxor-karnak');
      await takePhoto(tester);
      expect(find.byKey(const ValueKey('snapIdentifyNote')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('snapChip_great-hypostyle-hall')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('snapFallbackNote')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('snapPlay')));
      await tester.pumpAndSettle();
      expect(h.player.spoken, ['en:Has 134 columns. Built under Seti I.']);
      expect(h.gemini.jsonCalls + h.gemini.textCalls, 0);
    });

    testWidgets('Arabic without an Arabic voice shows the text in a card', (tester) async {
      final h = Harness(db: await seededDb(), voices: const {'en'});
      h.gemini.onJson = (_) async => {'subElementId': 'great-hypostyle-hall', 'confidence': 0.9};
      await pumpApp(tester, h, '/snap?placeId=luxor-karnak');
      await takePhoto(tester);
      expect(find.byKey(const ValueKey('snapTextCard')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('snapLangAr')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('snapTextCard')), findsOneWidget);
      expect(find.text('سرد عربي عن المكان.'), findsOneWidget);
      expect(h.gemini.prompts.last, contains('- تضم 134 عموداً.'));
      expect(h.cache.get<String>(LocalCache.settingsBox, snapLangKey), 'ar');
    });

    testWidgets('Wrong match writes a correction and thanks the visitor', (tester) async {
      final h = Harness(db: await seededDb());
      h.gemini.onJson = (_) async => {'subElementId': 'great-hypostyle-hall', 'confidence': 0.9};
      await pumpApp(tester, h, '/snap?placeId=luxor-karnak');
      await takePhoto(tester);
      await tester.tap(find.byKey(const ValueKey('snapWrong')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('wrong_sacred-lake')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('wrongSend')));
      await tester.pumpAndSettle();
      final docs = (await h.db.corrections.get()).docs;
      expect(docs, hasLength(1));
      final c = docs.single.data();
      expect(c['uid'], 'u1');
      expect(c['placeId'], 'luxor-karnak');
      expect(c['matchedSubElementId'], 'great-hypostyle-hall');
      expect(c['userNote'], contains('sacred-lake'));
      expect(find.text("Thanks! We'll check it."), findsOneWidget);
    });

    testWidgets('no position and no place opens the location map', (tester) async {
      final h = Harness(db: await seededDb());
      await pumpApp(tester, h, '/snap');
      expect(find.byType(SnapLocationScreen), findsOneWidget);
    });

    testWidgets('opened without a place, the map comes first on the GPS position; "Use this spot" returns', (tester) async {
      final h = Harness(db: await seededDb(), real: north(karnakPoint, 50));
      await pumpApp(tester, h, '/snap');
      expect(find.byType(SnapLocationScreen), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const ValueKey('snapLocHeadline'))).data, 'KARNAK TEMPLE · 50 M');
      await tester.tap(find.byKey(const ValueKey('snapLocUse')));
      await tester.pumpAndSettle();
      expect(find.byType(SnapLocationScreen), findsNothing);
      expect(find.text('GPS · Karnak Temple · 50 m (simulated)'), findsOneWidget);
    });

    testWidgets('opened from a place page, it goes straight to the photo', (tester) async {
      final h = Harness(db: await seededDb(), real: north(karnakPoint, 50));
      await pumpApp(tester, h, '/snap?placeId=luxor-karnak');
      expect(find.byType(SnapLocationScreen), findsNothing);
      expect(find.byKey(const ValueKey('snapGallery')), findsOneWidget);
    });

    testWidgets('a place without sub-elements: nothing to identify, with a map button', (tester) async {
      final h = Harness(db: await seededDb());
      await pumpApp(tester, h, '/snap?placeId=luxor-souk');
      expect(find.text('Nothing to identify here yet'), findsOneWidget);
      expect(find.byKey(const ValueKey('snapOpenMap')), findsOneWidget);
      expect(find.byKey(const ValueKey('snapGallery')), findsNothing);
    });

    testWidgets('a simulated spot near Karnak: "(simulated)" pill and Karnak\'s candidates', (tester) async {
      final h = Harness(db: await seededDb(), real: const LatLng(30.0444, 31.2357));
      h.sim.set(north(karnakPoint, 120));
      await pumpApp(tester, h, '/snap');
      await tester.tap(find.byKey(const ValueKey('snapLocBack')));
      await tester.pumpAndSettle();
      expect(find.text('GPS · Karnak Temple · 120 m (simulated)'), findsOneWidget);
      await takePhoto(tester);
      expect(find.byKey(const ValueKey('snapChip_great-hypostyle-hall')), findsOneWidget);
      expect(find.byKey(const ValueKey('snapChip_avenue-of-sphinxes')), findsNothing);
    });
  });

  // ---- location map --------------------------------------------------------

  group('Location map', () {
    String headline(WidgetTester tester) => tester.widget<Text>(find.byKey(const ValueKey('snapLocHeadline'))).data!;
    String sub(WidgetTester tester) => tester.widget<Pill>(find.byKey(const ValueKey('snapLocSub'))).label;

    testWidgets('the card says what is around the pin', (tester) async {
      final h = Harness(db: await seededDb());
      h.sim.set(north(karnakPoint, 100));
      await pumpApp(tester, h, '/snap/location');
      expect(headline(tester), 'KARNAK TEMPLE · 100 M');
      expect(sub(tester), '3 things to identify here');
      expect(find.text('Walk to Karnak Temple'), findsOneWidget);
    });

    testWidgets('opens at once on the last device position, without waiting for the GPS', (tester) async {
      final h = Harness(db: await seededDb(), real: north(karnakPoint, 100));
      h.location
        ..known = north(karnakPoint, 100)
        ..slow = Completer<void>();
      await pumpApp(tester, h, '/snap/location');
      expect(headline(tester), 'KARNAK TEMPLE · 100 M');
      h.location.slow!.complete();
    });

    testWidgets('opens on the last saved spot while the GPS is slow, then follows the GPS', (tester) async {
      final h = Harness(db: await seededDb(), real: north(karnakPoint, 100));
      await saveLastSnapSpot(h.cache, north(karnakPoint, 1500));
      h.location.slow = Completer<void>();
      await pumpApp(tester, h, '/snap/location');
      expect(headline(tester), 'NOTHING TO IDENTIFY HERE');
      h.location.slow!.complete();
      await tester.pumpAndSettle();
      expect(headline(tester), 'KARNAK TEMPLE · 100 M');
    });

    testWidgets('a pin the visitor moved stays when the GPS answers', (tester) async {
      final h = Harness(db: await seededDb(), real: north(karnakPoint, 100));
      await saveLastSnapSpot(h.cache, north(karnakPoint, 1500));
      h.location.slow = Completer<void>();
      await pumpApp(tester, h, '/snap/location');
      await tester.enterText(find.byKey(const ValueKey('snapLocSearch')), 'luxor temple');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('snapLocResult_luxor-temple')));
      await tester.pumpAndSettle();
      h.location.slow!.complete();
      await tester.pumpAndSettle();
      expect(headline(tester), 'LUXOR TEMPLE · 100 M');
    });

    testWidgets('no position yet: Egypt with a "finding" card, then the GPS spot', (tester) async {
      final h = Harness(db: await seededDb(), real: north(karnakPoint, 100));
      h.location.slow = Completer<void>();
      // Not pumpAndSettle: the spinner never settles, and the fake clock
      // would run past the GPS timeout.
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(h.app('/snap/location'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const ValueKey('snapLocFinding')), findsOneWidget);
      expect(find.text('FINDING YOUR LOCATION…'), findsOneWidget);
      h.location.slow!.complete();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('snapLocFinding')), findsNothing);
      expect(headline(tester), 'KARNAK TEMPLE · 100 M');
    });

    testWidgets('far away: nothing here, and the nearest place', (tester) async {
      final h = Harness(db: await seededDb());
      h.sim.set(north(karnakPoint, 1500));
      await pumpApp(tester, h, '/snap/location');
      expect(headline(tester), 'NOTHING TO IDENTIFY HERE');
      expect(sub(tester), 'Nearest: Karnak Temple, 1.5 km');
    });

    testWidgets('search finds English and Arabic names and moves the pin ~100 m north', (tester) async {
      final h = Harness(db: await seededDb());
      h.sim.set(north(karnakPoint, 5000));
      await pumpApp(tester, h, '/snap/location');
      await tester.enterText(find.byKey(const ValueKey('snapLocSearch')), 'luxor TEMPLE');
      await tester.pump();
      expect(find.byKey(const ValueKey('snapLocResult_luxor-temple')), findsOneWidget);
      expect(find.byKey(const ValueKey('snapLocResult_luxor-souk')), findsNothing, reason: 'only places with sub-elements');
      await tester.enterText(find.byKey(const ValueKey('snapLocSearch')), 'الكرنك');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('snapLocResult_luxor-karnak')));
      await tester.pumpAndSettle();
      expect(headline(tester), 'KARNAK TEMPLE · 100 M');
    });

    testWidgets('"Walk to" ends inside 400 m and the card flips to found', (tester) async {
      final h = Harness(db: await seededDb());
      h.sim.set(north(karnakPoint, 1000));
      await pumpApp(tester, h, '/snap/location');
      await tester.tap(find.byKey(const ValueKey('snapLocWalk')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(headline(tester), 'NOTHING TO IDENTIFY HERE');
      await tester.pump(const Duration(seconds: 3));
      expect(headline(tester), 'KARNAK TEMPLE · 100 M');
    });

    testWidgets('"Use this spot" sets the simulated position; "Use my real location" clears it', (tester) async {
      final h = Harness(db: await seededDb());
      h.sim.set(north(karnakPoint, 1000));
      await pumpApp(tester, h, '/snap/location');
      await tester.enterText(find.byKey(const ValueKey('snapLocSearch')), 'karnak');
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('snapLocResult_luxor-karnak')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('snapLocUse')));
      await tester.pumpAndSettle();
      expect(Geo.meters(h.sim.position!, karnakPoint), closeTo(100, 1));

      await tester.pumpWidget(const SizedBox());
      await pumpApp(tester, h, '/snap/location');
      await tester.tap(find.byKey(const ValueKey('snapLocReal')));
      await tester.pumpAndSettle();
      expect(h.sim.isSet, isFalse);
    });
  });
}
