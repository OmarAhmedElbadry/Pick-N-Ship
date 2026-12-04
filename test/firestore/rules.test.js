// Rules tests for /deliveries, run against the local Firestore emulator.
//
//   npm install --no-save @firebase/rules-unit-testing@^5 firebase@^10
//   npx firebase emulators:exec --only firestore --project demo-picknship \
//     "node test/firestore/rules.test.js"
//
// firebase.json at the repo root points the emulator at firestore.rules.
//
// Every user below is synthetic: four made-up uids, no real accounts, and the
// emulator is local, so nothing here reads or writes a real project.
//
// What this proves: who may read, create, edit and move a delivery. What it
// does not prove: the composite index. The emulator does not enforce indexes,
// so firestore.indexes.json is checked by inspection against the query in
// lib/services/firestore_delivery_repository.dart (customerId ascending,
// createdAt descending).
//
// A denied write logs "evaluation error" in the emulator output. That is the
// emulator evaluating the rule with no existing document; the denial is what
// the assertions check, and every allowed operation passes cleanly.

const fs = require('fs');
const path = require('path');
const {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} = require('@firebase/rules-unit-testing');
const {
  doc,
  getDoc,
  setDoc,
  updateDoc,
  deleteDoc,
} = require('firebase/firestore');

const CUSTOMER = 'customer-alice';
const OTHER_CUSTOMER = 'customer-bob';
const COURIER = 'courier-sam';
const OTHER_COURIER = 'courier-nour';

// The shape DeliveryOrder.toMap() writes.
const delivery = (overrides = {}) => ({
  id: 'dlv-1',
  customerId: CUSTOMER,
  pickup: {
    address: '12 El Geish St, Suez',
    contactName: 'Alice',
    contactPhone: '01000000000',
    notes: '',
    latitude: 29.9668,
    longitude: 32.5498,
  },
  dropoff: {
    address: '5 Corniche El Nil, Cairo',
    contactName: 'Mona',
    contactPhone: '01111111111',
    notes: '',
    latitude: null,
    longitude: null,
  },
  packageSize: 'medium',
  packageDescription: 'Documents',
  speed: 'express',
  status: 'searching',
  deliveryFee: 45,
  riderId: null,
  createdAt: '2026-12-04T09:00:00.000Z',
  scheduledFor: null,
  deliveredAt: null,
  ...overrides,
});

let passed = 0;
const failures = [];

async function check(name, fn) {
  try {
    await fn();
    passed += 1;
    console.log(`ok   ${name}`);
  } catch (error) {
    failures.push(name);
    console.log(`FAIL ${name} — ${error.message.split('\n')[0]}`);
  }
}

(async () => {
  const testEnv = await initializeTestEnvironment({
    projectId: 'demo-picknship',
    firestore: {
      rules: fs.readFileSync(
        path.join(__dirname, '..', '..', 'firestore.rules'),
        'utf8',
      ),
    },
  });

  const alice = testEnv.authenticatedContext(CUSTOMER).firestore();
  const bob = testEnv.authenticatedContext(OTHER_CUSTOMER).firestore();
  const courier = testEnv.authenticatedContext(COURIER).firestore();
  const otherCourier = testEnv.authenticatedContext(OTHER_COURIER).firestore();
  const anon = testEnv.unauthenticatedContext().firestore();

  const seed = (data) =>
    testEnv.withSecurityRulesDisabled(async (context) => {
      await setDoc(doc(context.firestore(), 'deliveries', data.id), data);
    });

  await check('a customer can create their own delivery', () =>
    assertSucceeds(setDoc(doc(alice, 'deliveries', 'dlv-1'), delivery({ status: 'draft' }))));

  await check('a customer cannot create a delivery for someone else', () =>
    assertFails(setDoc(doc(bob, 'deliveries', 'dlv-2'), delivery({ id: 'dlv-2' }))));

  await check('a customer cannot create a delivery that already has a driver', () =>
    assertFails(
      setDoc(doc(alice, 'deliveries', 'dlv-3'), delivery({ id: 'dlv-3', riderId: COURIER })),
    ));

  await check('a customer cannot create a delivery that is already moving', () =>
    assertFails(
      setDoc(doc(alice, 'deliveries', 'dlv-4'), delivery({ id: 'dlv-4', status: 'inTransit' })),
    ));

  await seed(delivery());

  await check('the owner can read their own delivery', () =>
    assertSucceeds(getDoc(doc(alice, 'deliveries', 'dlv-1'))));

  await check('another customer cannot read it', () =>
    assertFails(getDoc(doc(bob, 'deliveries', 'dlv-1'))));

  await check('a driver cannot read a job nobody has taken', () =>
    assertFails(getDoc(doc(otherCourier, 'deliveries', 'dlv-1'))));

  await check('a signed-out visitor cannot read it', () =>
    assertFails(getDoc(doc(anon, 'deliveries', 'dlv-1'))));

  await check('a driver can accept a searching job', () =>
    assertSucceeds(
      updateDoc(doc(courier, 'deliveries', 'dlv-1'), { riderId: COURIER, status: 'assigned' }),
    ));

  await check('the assigned driver can read the job', () =>
    assertSucceeds(getDoc(doc(courier, 'deliveries', 'dlv-1'))));

  await check('another driver cannot take it once it is assigned', () =>
    assertFails(
      updateDoc(doc(otherCourier, 'deliveries', 'dlv-1'), {
        riderId: OTHER_COURIER,
        status: 'assigned',
      }),
    ));

  await check('another driver cannot read it once it is assigned', () =>
    assertFails(getDoc(doc(otherCourier, 'deliveries', 'dlv-1'))));

  await check('the assigned driver can move the parcel along', async () => {
    await assertSucceeds(updateDoc(doc(courier, 'deliveries', 'dlv-1'), { status: 'pickedUp' }));
    await assertSucceeds(updateDoc(doc(courier, 'deliveries', 'dlv-1'), { status: 'inTransit' }));
    await assertSucceeds(
      updateDoc(doc(courier, 'deliveries', 'dlv-1'), {
        status: 'delivered',
        deliveredAt: '2026-12-04T10:30:00.000Z',
      }),
    );
  });

  await check('the assigned driver cannot push a status the app does not have', () =>
    assertFails(updateDoc(doc(courier, 'deliveries', 'dlv-1'), { status: 'lost' })));

  await check('the assigned driver cannot hand the job to someone else', () =>
    assertFails(updateDoc(doc(courier, 'deliveries', 'dlv-1'), { riderId: OTHER_COURIER })));

  await check('the customer cannot edit a delivery a driver already has', () =>
    assertFails(updateDoc(doc(alice, 'deliveries', 'dlv-1'), { deliveryFee: 1 })));

  await seed(delivery({ id: 'dlv-5' }));

  await check('the customer can still edit a booking no driver has taken', () =>
    assertSucceeds(
      updateDoc(doc(alice, 'deliveries', 'dlv-5'), { packageDescription: 'Documents and a key' }),
    ));

  await check('the customer cannot attach a driver to their own booking', () =>
    assertFails(updateDoc(doc(alice, 'deliveries', 'dlv-5'), { riderId: COURIER })));

  await check('nobody can delete a delivery', () =>
    assertFails(deleteDoc(doc(alice, 'deliveries', 'dlv-5'))));

  await testEnv.cleanup();

  console.log(`\n${passed} passed, ${failures.length} failed`);
  if (failures.length > 0) {
    console.log(`failed: ${failures.join('; ')}`);
    process.exit(1);
  }
})();
