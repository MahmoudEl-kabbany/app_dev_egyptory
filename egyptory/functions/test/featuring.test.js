const {test, before, after} = require('node:test');
const assert = require('node:assert/strict');
const {initializeApp} = require('firebase-admin/app');
const {getFirestore, GeoPoint, Timestamp} = require('firebase-admin/firestore');
const {getAuth} = require('firebase-admin/auth');

const project = 'demo-egyptory-featuring';
process.env.FIRESTORE_EMULATOR_HOST ||= '127.0.0.1:8085';
process.env.FIREBASE_AUTH_EMULATOR_HOST ||= '127.0.0.1:9099';
initializeApp({projectId: project});
const db = getFirestore();
const tokens = {};

async function call(name, uid, data) {
  const response = await fetch(`http://127.0.0.1:5001/${project}/europe-west1/${name}`, {
    method: 'POST',
    headers: {'Content-Type': 'application/json', ...(uid ? {Authorization: `Bearer ${tokens[uid]}`} : {})},
    body: JSON.stringify({data}),
  });
  const body = await response.json();
  if (body.error) throw Object.assign(new Error(body.error.message), {status: body.error.status});
  return body.result;
}

async function waitFor(read, predicate) {
  const deadline = Date.now() + 20000;
  while (Date.now() < deadline) {
    const value = await read();
    if (predicate(value)) return value;
    await new Promise((resolve) => setTimeout(resolve, 200));
  }
  assert.fail('Emulator trigger did not converge');
}

before(async () => {
  for (const [uid, role] of [['owner', 'restaurantOwner'], ['traveler', 'traveler']]) {
    await getAuth().createUser({uid, email: `${uid}@featuring.test`, password: 'DemoPass123!'});
    const response = await fetch('http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=demo', {
      method: 'POST',
      headers: {'Content-Type': 'application/json'},
      body: JSON.stringify({email: `${uid}@featuring.test`, password: 'DemoPass123!', returnSecureToken: true}),
    });
    tokens[uid] = (await response.json()).idToken;
    await db.doc(`users/${uid}`).set({role});
  }
  await db.doc('restaurants/nile-terrace').set({
    ownerId: 'owner',
    placeId: 'luxor-nile-terrace',
    cityId: 'luxor',
    familyFriendly: true,
    featuredUntil: null,
    featuredSlots: [],
    plansThisWeek: 0,
    pageTaps: 0,
    ratingAvg: 0,
  });
  await db.doc('places/luxor-nile-terrace').set({featured: false, ratingAvg: 0, ratingCount: 0});
});

after(() => db.terminate());

test('featuring requests validate ownership, replay safely, approve, and lock active campaigns', async () => {
  const request = {
    restaurantId: 'nile-terrace',
    requestId: 'campaign-one',
    periodDays: 7,
    slots: ['lunch', 'dinner'],
    familyTrips: true,
  };
  await assert.rejects(call('requestFeaturing', 'traveler', request));
  await assert.rejects(call('requestFeaturing', 'owner', {...request, periodDays: 14}));
  const created = await call('requestFeaturing', 'owner', request);
  assert.deepEqual(created, {requestId: 'campaign-one', status: 'pending'});
  const restaurant = await waitFor(
    () => db.doc('restaurants/nile-terrace').get(),
    (snapshot) => snapshot.get('activeFeaturingRequestId') === 'campaign-one',
  );
  assert.equal(restaurant.get('featuredSlots').length, 2);
  assert.equal(restaurant.get('featuredForFamilyTrips'), true);
  const approved = await db.doc('restaurants/nile-terrace/featuringRequests/campaign-one').get();
  assert.equal(approved.get('status'), 'approved');
  assert.equal((await db.doc('places/luxor-nile-terrace').get()).get('featured'), true);
  assert.deepEqual(await call('requestFeaturing', 'owner', request), {requestId: 'campaign-one', status: 'approved'});
  await assert.rejects(call('requestFeaturing', 'owner', {...request, requestId: 'campaign-two'}));
});

test('a later request expires an ended campaign without clearing its replacement', async () => {
  await db.doc('restaurants/nile-terrace').update({
    featuredUntil: Timestamp.fromDate(new Date(Date.now() - 1000)),
  });
  const result = await call('requestFeaturing', 'owner', {
    restaurantId: 'nile-terrace',
    requestId: 'campaign-two',
    periodDays: 30,
    slots: ['dinner'],
    familyTrips: false,
  });
  assert.equal(result.status, 'pending');
  await waitFor(
    () => db.doc('restaurants/nile-terrace').get(),
    (snapshot) => snapshot.get('activeFeaturingRequestId') === 'campaign-two',
  );
  assert.equal((await db.doc('restaurants/nile-terrace/featuringRequests/campaign-one').get()).get('status'), 'expired');
  assert.equal((await db.doc('places/luxor-nile-terrace').get()).get('featured'), true);

  await db.doc('restaurants/nile-terrace').update({
    name: 'Updated Terrace',
    nameEn: 'Updated Terrace',
    nameAr: 'تراس محدث',
    cityId: 'luxor',
    location: new GeoPoint(25.7005, 32.6378),
    openingHours: {mon: [{open: 720, close: 1380}]},
    avgVisitMin: 75,
    tags: ['street-food'],
    outdoor: false,
  });
  const mirrored = await waitFor(
    () => db.doc('places/luxor-nile-terrace').get(),
    (snapshot) => snapshot.get('nameEn') === 'Updated Terrace',
  );
  assert.equal(mirrored.get('restaurantId'), 'nile-terrace');
  assert.equal(mirrored.get('featured'), true);
  assert.equal(mirrored.get('ratingCount'), 0);

  await db.doc('reviews/restaurant-review').set({
    targetType: 'restaurant',
    targetId: 'nile-terrace',
    authorId: 'traveler',
    authorName: 'Traveler',
    rating: 4,
    hidden: false,
  });
  await waitFor(
    () => db.doc('restaurants/nile-terrace').get(),
    (snapshot) => snapshot.get('ratingAvg') === 4,
  );
  assert.equal((await db.doc('places/luxor-nile-terrace').get()).get('ratingCount'), 1);
  await db.doc('reviews/restaurant-review').update({hidden: true});
  await waitFor(
    () => db.doc('restaurants/nile-terrace').get(),
    (snapshot) => snapshot.get('ratingAvg') === 0,
  );
  assert.equal((await db.doc('places/luxor-nile-terrace').get()).get('ratingCount'), 0);
});

test('restaurant page taps and plans count unique viewer-days and trip-weeks', async () => {
  assert.deepEqual(await call('recordRestaurantPageTap', 'owner', {restaurantId: 'nile-terrace'}), {recorded: false});
  assert.deepEqual(await call('recordRestaurantPageTap', 'traveler', {restaurantId: 'nile-terrace'}), {recorded: true});
  assert.deepEqual(await call('recordRestaurantPageTap', 'traveler', {restaurantId: 'nile-terrace'}), {recorded: false});
  assert.equal((await db.doc('restaurants/nile-terrace').get()).get('pageTaps'), 1);

  await db.doc('trips/plan-demo').set({status: 'planning', memberIds: ['owner']});
  await db.doc('trips/plan-demo/stops/one').set({placeId: 'luxor-nile-terrace', dayIndex: 0, order: 0});
  await waitFor(
    () => db.doc('restaurants/nile-terrace').get(),
    (snapshot) => snapshot.get('plansThisWeek') === 1,
  );
  await db.doc('trips/plan-demo/stops/two').set({placeId: 'luxor-nile-terrace', dayIndex: 0, order: 1});
  await new Promise((resolve) => setTimeout(resolve, 500));
  assert.equal((await db.doc('restaurants/nile-terrace').get()).get('plansThisWeek'), 1);
  await db.doc('trips/plan-demo/stops/one').delete();
  await db.doc('trips/plan-demo/stops/two').delete();
  await waitFor(
    () => db.doc('restaurants/nile-terrace').get(),
    (snapshot) => snapshot.get('plansThisWeek') === 0,
  );
});
