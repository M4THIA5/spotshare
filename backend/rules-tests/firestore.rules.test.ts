import { readFileSync } from 'node:fs';

import {
  assertFails,
  initializeTestEnvironment,
  type RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import { collection, deleteDoc, doc, getDoc, getDocs, setDoc } from 'firebase/firestore';
import { afterAll, beforeAll, beforeEach, describe, it } from 'vitest';

let testEnv: RulesTestEnvironment;

beforeAll(async () => {
  // Hôte et port de l'émulateur : fournis par `firebase emulators:exec`.
  testEnv = await initializeTestEnvironment({
    projectId: 'demo-spotshare',
    firestore: {
      rules: readFileSync(new URL('../../firestore.rules', import.meta.url), 'utf8'),
    },
  });
});

beforeEach(async () => {
  await testEnv.clearFirestore();
  // Document déjà présent, créé en contournant les règles.
  await testEnv.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), 'unknown/existing'), { value: 1 });
  });
});

afterAll(async () => {
  await testEnv?.cleanup();
});

/** Firestore vu par l'utilisateur `uid`, ou par un visiteur non connecté. */
function firestoreAs(uid: string | null) {
  const context = uid === null ? testEnv.unauthenticatedContext() : testEnv.authenticatedContext(uid);
  return context.firestore();
}

// Une collection sans règle dédiée reste inaccessible, même connecté.
describe.each([
  { who: 'visiteur non connecté', uid: null },
  { who: 'utilisateur connecté', uid: 'alice' },
])('refus par défaut — $who', ({ uid }) => {
  it('ne lit pas un document', async () => {
    await assertFails(getDoc(doc(firestoreAs(uid), 'unknown/existing')));
  });

  it('ne liste pas une collection', async () => {
    await assertFails(getDocs(collection(firestoreAs(uid), 'unknown')));
  });

  it('ne crée pas de document', async () => {
    await assertFails(setDoc(doc(firestoreAs(uid), 'unknown/new'), { value: 1 }));
  });

  it('ne modifie pas un document', async () => {
    await assertFails(setDoc(doc(firestoreAs(uid), 'unknown/existing'), { value: 2 }));
  });

  it('ne supprime pas un document', async () => {
    await assertFails(deleteDoc(doc(firestoreAs(uid), 'unknown/existing')));
  });
});
