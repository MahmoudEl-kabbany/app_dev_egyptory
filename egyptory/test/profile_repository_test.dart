import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:egyptory/core/firestore/db.dart';
import 'package:egyptory/core/models/models.dart';
import 'package:egyptory/features/profile/data/profile_photos.dart';
import 'package:egyptory/features/profile/data/profile_repository.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore firestore;
  late ProfileRepository repo;
  setUp(() {
    firestore = FakeFirebaseFirestore();
    repo = ProfileRepository(Db(firestore));
  });

  test('a second onboarding finish preserves both winning documents and their photo', () async {
    const winner = AppUser(
      uid: 'u1',
      displayName: 'First',
      nationality: 'EG',
      photoUrl: 'winner',
      visibility: ProfileVisibility(nationality: false),
    );
    expect(await repo.saveProfile(winner), isTrue);
    final private = firestore.doc('users/u1');
    final public = firestore.doc('publicProfiles/u1');
    final originalPrivate = (await private.get()).data();
    final originalPublic = (await public.get()).data();
    expect(
      await repo.saveProfile(
        const AppUser(
          uid: 'u1',
          displayName: 'Second',
          nationality: 'EG',
          photoUrl: 'loser',
        ),
      ),
      isFalse,
    );
    expect((await private.get()).data(), originalPrivate);
    expect((await public.get()).data(), originalPublic);
    expect(originalPublic!['nationality'], isNull);
  });

  test('each photo upload has its own owner-deletable revision', () {
    final paths = List.generate(2, (_) => ProfilePhotos.newUploadPath('u1'));
    expect(paths.toSet(), hasLength(2));
    expect(
      paths,
      everyElement(matches(r'^users/u1/profile-[0-9a-f]{32}\.jpg$')),
    );
  });

  test('saving an old form preserves tokens, creation date, premium and public stats', () async {
    final private = firestore.doc('users/u1');
    final public = firestore.doc('publicProfiles/u1');
    final date = Timestamp.fromDate(DateTime.utc(2023));
    await private.set({
      'displayName': 'Magdy',
      'role': 'traveler',
      'createdAt': date,
    });
    final old = (await repo.watchUser('u1').first)!;
    await repo.addFcmToken('u1', 'new-phone');
    await private.update({'isPremium': true});
    await public.set({'plansJoined': 3});
    await repo.saveProfile(old.copyWith(displayName: 'Mahmoud'), original: old);
    await Future<void>.delayed(
      Duration.zero,
    ); // The fake transaction schedules updates asynchronously.
    expect(
      (await private.get()).data(),
      containsPair('displayName', 'Mahmoud'),
    );
    expect((await private.get())['fcmTokens'], ['new-phone']);
    expect((await private.get())['isPremium'], true);
    expect((await private.get())['createdAt'], date);
    expect((await public.get())['plansJoined'], 3);
  });

  test('premium toggle changes only the private entitlement field', () async {
    final ref = firestore.doc('users/u1');
    await ref.set({
      'displayName': 'Owner',
      'role': 'restaurantOwner',
      'isPremium': false,
      'visibility': {'age': false},
    });

    await repo.setPremium('u1', true);

    final saved = (await ref.get()).data()!;
    expect(saved['isPremium'], isTrue);
    expect(saved['role'], 'restaurantOwner');
    expect(saved['visibility'], {'age': false});
  });

  test(
    'a second editor cannot republish private details from a stale snapshot',
    () async {
      const all = ProfileVisibility(gender: true, age: true);
      const profile = AppUser(
        uid: 'u1',
        displayName: 'Magdy',
        email: 'magdy@example.com',
        birthYear: 1998,
        gender: Gender.male,
        nationality: 'EG',
        languages: ['ar'],
        homeCityId: 'cairo',
        visibility: all,
      );
      await repo.saveProfile(profile);
      final shared = await repo.getPublicProfile('u1');
      expect(
        [
          shared!.gender,
          shared.age,
          shared.nationality,
          shared.languages,
          shared.homeCityId,
        ],
        [
          Gender.male,
          DateTime.now().year - 1998,
          'EG',
          ['ar'],
          'cairo',
        ],
      );
      const hidden = ProfileVisibility(
        nationality: false,
        languages: false,
        homeCity: false,
      );
      await repo.saveProfile(
        profile.copyWith(visibility: hidden),
        original: profile,
      );
      await Future<void>.delayed(Duration.zero);
      await repo.saveProfile(
        profile.copyWith(displayName: 'Mahmoud'),
        original: profile,
      );
      await Future<void>.delayed(Duration.zero);
      final public = (await firestore.doc('publicProfiles/u1').get()).data()!;
      expect(public['displayName'], 'Mahmoud');
      for (final field in [
        'age',
        'gender',
        'homeCityId',
        'languages',
        'nationality',
      ]) {
        expect(public[field], isNull, reason: field);
      }
      expect(public.containsKey('email'), false);
      expect(public.containsKey('birthYear'), false);
      final private = (await repo.watchUser('u1').first)!;
      expect(private.homeCityId, 'cairo');
      expect(private.birthYear, 1998);
      expect(private.languages, ['ar']);
      expect(private.gender, Gender.male);
      expect(private.nationality, 'EG');
    },
  );

  test('explicitly clearing optional values clears both documents', () async {
    const initial = AppUser(
      uid: 'u1',
      displayName: 'M',
      nationality: 'EG',
      homeCityId: 'cairo',
      photoUrl: 'old',
      birthYear: 1997,
      languages: ['ar'],
    );
    await repo.saveProfile(initial);
    await repo.saveProfile(
      const AppUser(uid: 'u1', displayName: 'M'),
      original: initial,
    );
    await Future<void>.delayed(Duration.zero);
    final user = (await repo.watchUser('u1').first)!;
    final public = (await repo.getPublicProfile('u1'))!;
    expect([
      user.birthYear,
      user.photoUrl,
      user.homeCityId,
      user.nationality,
    ], everyElement(isNull));
    expect([
      public.age,
      public.photoUrl,
      public.homeCityId,
      public.nationality,
    ], everyElement(isNull));
    expect(user.languages, isEmpty);
    expect(public.languages, isEmpty);
    expect(
      (await firestore.doc('publicProfiles/u1').get()).data()!.containsKey(
        'pendingPhotoRemovals',
      ),
      false,
    );
    await expectLater(
      repo.removePendingPhotos('u1', (_) async => throw StateError('offline')),
      throwsStateError,
    );
    final removed = <String>[];
    final relaunched = ProfileRepository(Db(firestore));
    await relaunched.removePendingPhotos('u1', (url) async => removed.add(url));
    await relaunched.removePendingPhotos('u1', (url) async => removed.add(url));
    expect(removed, ['old']);
  });
}
