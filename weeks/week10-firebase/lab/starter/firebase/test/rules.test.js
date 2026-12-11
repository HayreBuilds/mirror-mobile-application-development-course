// Security-rule tests for YOUR rules. They run against the Firestore
// emulator, not a real project. They read firestore.rules in the folder
// above this one (lab/starter/firebase/firestore.rules), so some of them
// fail until you finish Task 5.
//
// From the repository root:
//   cd weeks/week10-firebase/lab/starter/firebase
//   npm install
//   firebase emulators:exec --only firestore "npm test"
//
// To run the same tests against weak.rules (Task 5a):
//   firebase emulators:exec --only firestore "npm run test:weak"
// The output names the rules file at the start of each test name.

const { readFileSync } = require('fs');
const path = require('path');
const {
  initializeTestEnvironment,
  assertFails,
  assertSucceeds,
} = require('@firebase/rules-unit-testing');
const { doc, getDoc, setDoc, deleteDoc, updateDoc, Timestamp } =
  require('firebase/firestore');

const rulesFile = process.env.RULES_FILE || 'firestore.rules';

let testEnv;

const item = (uid, overrides = {}) => ({
  title: 'Blue backpack',
  description: 'Left in the library',
  status: 'lost',
  authorUid: uid,
  authorName: 'Sara',
  createdAt: Timestamp.now(),
  ...overrides,
});

// Stores Sara's post as lost_found/a without checking the rules.
const saraHasAPost = () =>
  testEnv.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'lost_found/a'), item('sara'));
  });

beforeAll(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: 'campus-companion-rules-test',
    firestore: {
      rules: readFileSync(path.join(__dirname, '..', rulesFile), 'utf8'),
    },
  });
});

afterAll(() => testEnv.cleanup());
beforeEach(() => testEnv.clearFirestore());

describe(`rules in ${rulesFile}`, () => {
  test('a signed-out user cannot read the board', async () => {
    const db = testEnv.unauthenticatedContext().firestore();
    await assertFails(getDoc(doc(db, 'lost_found/x')));
  });

  test('a signed-in user can read the board', async () => {
    const db = testEnv.authenticatedContext('sara').firestore();
    await assertSucceeds(getDoc(doc(db, 'lost_found/x')));
  });

  test('a user can create a post in their own name', async () => {
    const db = testEnv.authenticatedContext('sara').firestore();
    await assertSucceeds(setDoc(doc(db, 'lost_found/a'), item('sara')));
  });

  test('a user cannot post in someone else\'s name', async () => {
    const db = testEnv.authenticatedContext('sara').firestore();
    await assertFails(setDoc(doc(db, 'lost_found/a'), item('abel')));
  });

  test('a post with an empty title is rejected', async () => {
    const db = testEnv.authenticatedContext('sara').firestore();
    await assertFails(setDoc(doc(db, 'lost_found/a'), item('sara', { title: '' })));
  });

  test('a post with an unknown status is rejected', async () => {
    const db = testEnv.authenticatedContext('sara').firestore();
    await assertFails(setDoc(doc(db, 'lost_found/a'), item('sara', { status: 'maybe' })));
  });

  test('only the author may update or delete', async () => {
    await saraHasAPost();

    const abel = testEnv.authenticatedContext('abel').firestore();
    await assertFails(updateDoc(doc(abel, 'lost_found/a'), { status: 'returned' }));
    await assertFails(deleteDoc(doc(abel, 'lost_found/a')));

    const sara = testEnv.authenticatedContext('sara').firestore();
    await assertSucceeds(updateDoc(doc(sara, 'lost_found/a'), { status: 'returned' }));
    await assertSucceeds(deleteDoc(doc(sara, 'lost_found/a')));
  });

  test('other collections are closed', async () => {
    const db = testEnv.authenticatedContext('sara').firestore();
    await assertFails(setDoc(doc(db, 'secrets/a'), { x: 1 }));
  });

  // TODO(lab): Task 5a — add two tests here, one for each request that
  // weak.rules allows but should deny. Each test must fail with
  // `npm run test:weak` and pass with `npm test` once Task 5c is done.

  // TODO(lab): Task 5b — before you change firestore.rules, add the test
  // 'the author cannot hand a post to someone else': Sara updates her own
  // post and sets authorUid to 'abel'. Run `npm test` and see it fail.
});
