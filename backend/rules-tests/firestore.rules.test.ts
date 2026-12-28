import { readFileSync } from 'node:fs';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
  type RulesTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  type DocumentData,
  getDoc,
  getDocs,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
} from 'firebase/firestore';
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
  await seed('unknown/existing', { value: 1 });
});

afterAll(async () => {
  await testEnv?.cleanup();
});

/** Firestore vu par l'utilisateur `uid`, ou par un visiteur non connecté. */
function firestoreAs(uid: string | null) {
  const context = uid === null ? testEnv.unauthenticatedContext() : testEnv.authenticatedContext(uid);
  return context.firestore();
}

/** Écrit un document en contournant les règles, pour préparer un test. */
function seed(path: string, data: DocumentData) {
  return testEnv.withSecurityRulesDisabled(async (context) => {
    await setDoc(doc(context.firestore(), path), data);
  });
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

// docs/backend.md §4.3
describe('users/{uid}', () => {
  const preferences = {
    localeCode: null,
    themeMode: 'system',
    favoriteCategories: [],
  };

  /** Profil valide, tel que l'app le crée au premier login. */
  const newProfile = (changes: Record<string, unknown> = {}) => ({
    displayName: 'Alice',
    avatarUrl: null,
    bio: '',
    preferences,
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    ...changes,
  });

  const create = (uid: string, changes?: Record<string, unknown>) =>
    setDoc(doc(firestoreAs(uid), 'users/alice'), newProfile(changes));

  describe('lecture', () => {
    it('un profil est lisible par tout utilisateur connecté', async () => {
      await seed('users/alice', newProfile());

      await assertSucceeds(getDoc(doc(firestoreAs('bob'), 'users/alice')));
    });

    it('un profil est illisible par un visiteur non connecté', async () => {
      await seed('users/alice', newProfile());

      await assertFails(getDoc(doc(firestoreAs(null), 'users/alice')));
    });
  });

  describe('création', () => {
    it('son propre profil : autorisée', async () => {
      await assertSucceeds(create('alice'));
    });

    it('le profil d’un autre : refusée', async () => {
      await assertFails(create('bob'));
    });

    it('champ manquant : refusée', async () => {
      const { bio, ...withoutBio } = newProfile();

      await assertFails(setDoc(doc(firestoreAs('alice'), 'users/alice'), withoutBio));
    });

    it.each([
      ['nom de 2 caractères', { displayName: 'Al' }],
      ['nom de 40 caractères', { displayName: 'a'.repeat(40) }],
      ['bio de 300 caractères', { bio: 'a'.repeat(300) }],
      ['langue choisie', { preferences: { ...preferences, localeCode: 'fr' } }],
    ])('%s : autorisée', async (_, changes) => {
      await assertSucceeds(create('alice', changes));
    });

    it.each([
      ['champ en trop', { admin: true }],
      ['nom de 1 caractère', { displayName: 'A' }],
      ['nom de 41 caractères', { displayName: 'a'.repeat(41) }],
      ['bio de 301 caractères', { bio: 'a'.repeat(301) }],
      ['avatar qui n’est pas un texte', { avatarUrl: 42 }],
      ['langue inconnue', { preferences: { ...preferences, localeCode: 'de' } }],
      ['thème inconnu', { preferences: { ...preferences, themeMode: 'sepia' } }],
      ['préférence en trop', { preferences: { ...preferences, extra: 1 } }],
      ['préférence manquante', { preferences: { themeMode: 'system' } }],
      [
        '6 catégories favorites',
        { preferences: { ...preferences, favoriteCategories: Array(6).fill('cafe') } },
      ],
      ['createdAt choisi par le client', { createdAt: Timestamp.fromMillis(0) }],
      ['updatedAt choisi par le client', { updatedAt: Timestamp.fromMillis(0) }],
    ])('%s : refusée', async (_, changes) => {
      await assertFails(create('alice', changes));
    });
  });

  describe('modification', () => {
    beforeEach(() => seed('users/alice', newProfile()));

    const update = (uid: string, changes: Record<string, unknown>) =>
      updateDoc(doc(firestoreAs(uid), 'users/alice'), {
        updatedAt: serverTimestamp(),
        ...changes,
      });

    it('sa propre bio : autorisée', async () => {
      await assertSucceeds(update('alice', { bio: 'Cafés' }));
    });

    it('le profil d’un autre : refusée', async () => {
      await assertFails(update('bob', { bio: 'Cafés' }));
    });

    it('contenu invalide : refusée', async () => {
      await assertFails(update('alice', { displayName: 'A' }));
    });

    it('createdAt est figé', async () => {
      await assertFails(update('alice', { createdAt: serverTimestamp() }));
    });

    it('updatedAt doit être l’heure du serveur', async () => {
      await assertFails(update('alice', { updatedAt: Timestamp.fromMillis(0) }));
    });
  });

  describe('suppression', () => {
    beforeEach(() => seed('users/alice', newProfile()));

    it('son propre profil : autorisée', async () => {
      await assertSucceeds(deleteDoc(doc(firestoreAs('alice'), 'users/alice')));
    });

    it('le profil d’un autre : refusée', async () => {
      await assertFails(deleteDoc(doc(firestoreAs('bob'), 'users/alice')));
    });
  });
});
