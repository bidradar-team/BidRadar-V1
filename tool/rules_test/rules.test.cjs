const fs = require('node:fs');
const path = require('node:path');
const { after, before, beforeEach, test } = require('node:test');
const {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} = require('@firebase/rules-unit-testing');
const { doc, getDoc, setDoc } = require('firebase/firestore');

const projectId = 'demo-bidradar-rules';
let testEnv;

before(async () => {
  testEnv = await initializeTestEnvironment({
    projectId,
    firestore: {
      rules: fs.readFileSync(path.resolve(__dirname, '../../firestore.rules'), 'utf8'),
    },
  });
});

beforeEach(async () => {
  await testEnv.clearFirestore();
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    await setDoc(doc(db, 'companies/acme'), {
      ownerUid: 'owner',
      members: { owner: 'owner', manager: 'bid_manager' },
      memberEmails: {},
    });
    await setDoc(doc(db, 'profiles/acme'), { name: 'Acme' });
  });
});

after(async () => {
  await testEnv.cleanup();
});

test('users can only read and write their own user document', async () => {
  const ownerDb = testEnv.authenticatedContext('owner').firestore();
  const managerDb = testEnv.authenticatedContext('manager').firestore();

  await assertSucceeds(setDoc(doc(ownerDb, 'users/owner'), { companyId: 'acme' }));
  await assertFails(getDoc(doc(managerDb, 'users/owner')));
  await assertFails(setDoc(doc(managerDb, 'users/owner'), { companyId: 'other' }));
});

test('only company members can read company data', async () => {
  const managerDb = testEnv.authenticatedContext('manager').firestore();
  const outsiderDb = testEnv.authenticatedContext('outsider').firestore();

  await assertSucceeds(getDoc(doc(managerDb, 'profiles/acme')));
  await assertFails(getDoc(doc(outsiderDb, 'profiles/acme')));
});

test('only the company owner can create approvals', async () => {
  const ownerDb = testEnv.authenticatedContext('owner').firestore();
  const managerDb = testEnv.authenticatedContext('manager').firestore();
  const approval = { companyId: 'acme', by: 'owner' };

  await assertSucceeds(setDoc(doc(ownerDb, 'approvals/owner-approval'), approval));
  await assertFails(
    setDoc(doc(managerDb, 'approvals/manager-approval'), {
      companyId: 'acme',
      by: 'manager',
    }),
  );
});
