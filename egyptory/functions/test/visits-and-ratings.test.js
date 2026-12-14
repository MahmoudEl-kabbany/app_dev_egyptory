const {test, before, after} = require('node:test');
const assert = require('node:assert/strict');
const {initializeApp} = require('firebase-admin/app');
const {getFirestore, GeoPoint} = require('firebase-admin/firestore');
const {getAuth} = require('firebase-admin/auth');
const project = 'demo-egyptory-visits';
process.env.FIRESTORE_EMULATOR_HOST ||= '127.0.0.1:8085';
process.env.FIREBASE_AUTH_EMULATOR_HOST ||= '127.0.0.1:9099';
initializeApp({projectId:project});
const db=getFirestore();
const tokens={};
async function call(name, uid, data) {
  const response=await fetch(`http://127.0.0.1:5001/${project}/europe-west1/${name}`,{
    method:'POST',headers:{'Content-Type':'application/json',...(uid?{Authorization:`Bearer ${tokens[uid]}`}:{})},
    body:JSON.stringify({data})});
  const body=await response.json();
  if(body.error) throw Object.assign(new Error(body.error.message),{status:body.error.status});
  return body.result;
}
async function waitFor(read, predicate) {
  const deadline=Date.now()+20000;
  while(Date.now()<deadline){const value=await read();if(predicate(value))return value;await new Promise(r=>setTimeout(r,200));}
  assert.fail('Emulator trigger did not converge');
}
before(async()=>{
  for(const uid of ['alice','bob']){
    await getAuth().createUser({uid,email:`${uid}@visits.test`,password:'DemoPass123!'});
    const response=await fetch(`http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=demo`,{
      method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({email:`${uid}@visits.test`,password:'DemoPass123!',returnSecureToken:true})});
    tokens[uid]=(await response.json()).idToken;
    await db.doc(`users/${uid}`).set({role:'traveler',homeCityId:uid==='bob'?'luxor':'cairo'});
    await db.doc(`publicProfiles/${uid}`).set({displayName:uid,nationality:uid==='alice'?'FR':'EG'});
  }
  await db.doc('places/karnak').set({cityId:'luxor',location:new GeoPoint(25.7188,32.6573)});
  await db.doc('places/temple').set({cityId:'luxor',location:new GeoPoint(25.6995,32.6390)});
  await db.doc('trips/demo').set({cityId:'luxor',status:'completed',memberIds:['alice','bob'],organizerId:'alice'});
  await db.doc('trips/demo/stops/one').set({placeId:'karnak'});
  await db.doc('trips/demo/stops/two').set({placeId:'temple'});
});
after(()=>db.terminate());
test('two travelers check in, revisit and retry without duplicate history or stamps',async()=>{
  const position={placeId:'karnak',latitude:25.7188,longitude:32.6573,simulated:true,attemptId:'a1'};
  assert.equal((await call('checkIn','alice',{...position,latitude:30})).verified,false);
  await assert.rejects(call('checkIn',null,position));
  await Promise.all([call('checkIn','alice',position),call('checkIn','alice',position)]);
  await call('checkIn','alice',{...position,attemptId:'a2'});
  assert.equal((await db.collection('users/alice/visits').get()).size,2);
  assert.equal((await db.collection('users/bob/visits').get()).size,0);
  assert.equal((await call('checkIn','alice',{...position,attemptId:'far',latitude:30})).verified,false);
  assert.equal((await db.doc('checkIns/alice_karnak').get()).get('verified'),true);
  await call('checkIn','bob',{...position,attemptId:'b1'});
  await waitFor(()=>db.doc('publicProfiles/alice').get(),p=>p.get('citiesExplored')===1);
  assert.deepEqual((await db.doc('publicProfiles/alice').get()).get('unlockedCityIds'),['luxor']);
  await assert.rejects(call('checkIn','alice',{...position,radiusMeters:500}));
});
test('feedback validates targets and retries both accounts without double counting',async()=>{
  const row={tripId:'demo',targetType:'tripMate',targetId:'bob',rating:5};
  await Promise.all([call('submitTripFeedback','alice',row),call('submitTripFeedback','alice',row)]);
  await call('submitTripFeedback','alice',row);
  await call('submitTripFeedback','bob',{...row,targetId:'alice',rating:4});
  await assert.rejects(call('submitTripFeedback','alice',{...row,targetId:'alice'}));
  await assert.rejects(call('submitTripFeedback','alice',{...row,targetType:'city',targetId:'cairo'}));
  await assert.rejects(call('submitTripFeedback','alice',{...row,targetType:'place',targetId:'temple',stopId:'one'}));
  await call('submitTripFeedback','bob',{...row,targetType:'place',targetId:'temple',stopId:'two',rating:3});
  const bob=await waitFor(()=>db.doc('publicProfiles/bob').get(),p=>p.get('tripMateRating.count')===1);
  assert.equal(bob.get('tripMateRating.avg'),5);
  await waitFor(()=>db.doc('places/temple').get(),p=>p.get('ratingCount')===1);
  const reviews=await db.collection('reviews').where('targetType','==','place').get();
  await reviews.docs[0].ref.update({rating:5});
  await waitFor(()=>db.doc('places/temple').get(),p=>p.get('ratingAvg')===5);
  await reviews.docs[0].ref.delete();
  await waitFor(()=>db.doc('places/temple').get(),p=>p.get('ratingCount')===0);
  assert.equal((await db.collection('reviews').where('authorId','==','alice').where('targetType','==','tripMate').get()).size,1);
});

test('visible place and restaurant reviews update both linked ratings',async()=>{
  await db.doc('restaurants/nile-terrace').set({placeId:'luxor-nile-terrace',ratingAvg:0});
  await db.doc('places/luxor-nile-terrace').set({restaurantId:'nile-terrace',ratingAvg:0,ratingCount:0});
  await db.doc('reviews/restaurant-one').set({targetType:'restaurant',targetId:'nile-terrace',rating:4,hidden:false});
  await db.doc('reviews/restaurant-two').set({targetType:'restaurant',targetId:'nile-terrace',rating:5,hidden:false});
  await waitFor(()=>db.doc('restaurants/nile-terrace').get(),r=>r.get('ratingAvg')===4.5);
  let place=await waitFor(()=>db.doc('places/luxor-nile-terrace').get(),p=>p.get('ratingCount')===2);
  assert.equal(place.get('ratingAvg'),4.5);

  const placeReview = db.doc('reviews/linked-place');
  await placeReview.set({targetType:'place',targetId:'luxor-nile-terrace',rating:3,hidden:false});
  await waitFor(()=>db.doc('restaurants/nile-terrace').get(),r=>r.get('ratingAvg')===4);
  place=await waitFor(()=>db.doc('places/luxor-nile-terrace').get(),p=>p.get('ratingCount')===3);
  assert.equal(place.get('ratingAvg'),4);

  await db.doc('reviews/restaurant-two').update({hidden:true});
  await waitFor(()=>db.doc('restaurants/nile-terrace').get(),r=>r.get('ratingAvg')===3.5);
  place=await waitFor(()=>db.doc('places/luxor-nile-terrace').get(),p=>p.get('ratingCount')===2);
  assert.equal(place.get('ratingAvg'),3.5);

  await db.doc('reviews/restaurant-one').delete();
  await waitFor(()=>db.doc('restaurants/nile-terrace').get(),r=>r.get('ratingAvg')===3);
  await placeReview.delete();
  await waitFor(()=>db.doc('restaurants/nile-terrace').get(),r=>r.get('ratingAvg')===0);
  place=await waitFor(()=>db.doc('places/luxor-nile-terrace').get(),p=>p.get('ratingCount')===0);
  assert.equal(place.get('ratingAvg'),0);
});

test('check-in radius boundaries and legacy visit migration', async () => {
  const degrees = (meters) => meters / 6371000 * 180 / Math.PI;
  const base = {placeId:'temple',longitude:32.6390,simulated:true};
  assert.equal((await call('checkIn','alice',{...base,latitude:25.6995+degrees(249.99),attemptId:'inside'})).verified,true);
  assert.equal((await call('checkIn','alice',{...base,latitude:25.6995+degrees(250),attemptId:'boundary'})).verified,true);
  assert.equal((await call('checkIn','alice',{...base,latitude:25.6995+degrees(250.01),attemptId:'outside'})).verified,false);
  const first = await db.doc('checkIns/alice_temple').get();
  const firstDate = first.get('createdAt');
  await call('checkIn','alice',{...base,latitude:25.6995,attemptId:'repeat'});
  assert.equal((await db.doc('checkIns/alice_temple').get()).get('createdAt').toMillis(),firstDate.toMillis());
  await db.doc('checkIns/bob_temple').set({uid:'bob',placeId:'temple',cityId:'luxor',verified:true,
    location:new GeoPoint(25.6995,32.6390),createdAt:new Date('2026-01-01')});
  await call('checkIn','bob',{...base,latitude:25.6995,attemptId:'new-after-legacy'});
  assert.equal((await db.doc('users/bob/visits/legacy_temple').get()).exists,true);
  assert.equal((await db.doc('users/bob/visits/new-after-legacy').get()).exists,true);
});

test('feedback adopts older IDs and rejects incomplete-trip or nonmember submissions', async () => {
  const row={tripId:'demo',targetType:'city',targetId:'luxor',rating:4};
  await db.doc('reviews/legacy-city').set({...row,authorId:'alice',authorName:'Alice',hidden:false});
  assert.equal((await call('submitTripFeedback','alice',row)).id,'legacy-city');
  await db.doc('trips/demo').update({status:'planning'});
  await assert.rejects(call('submitTripFeedback','bob',row));
  await db.doc('trips/demo').update({status:'completed',memberIds:['alice']});
  await assert.rejects(call('submitTripFeedback','bob',row));
  await db.doc('trips/demo').update({memberIds:['alice','bob']});
});
