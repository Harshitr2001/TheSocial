import { readFileSync } from 'node:fs';
import { initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { doc, serverTimestamp, setDoc } from 'firebase/firestore';

const rulesFile = (name) => readFileSync(new URL(`../../${name}`, import.meta.url), 'utf8');

// A project id of its own, so the tests never touch the demo data.
export const createEnvironment = () =>
  initializeTestEnvironment({
    projectId: 'demo-thesocial-test',
    firestore: { host: '127.0.0.1', port: 4222, rules: rulesFile('firestore.rules') },
    storage: { host: '127.0.0.1', port: 4223, rules: rulesFile('storage.rules') },
  });

export const people = {
  asha: { useruid: 'asha', username: 'Asha', userimage: null },
  ravi: { useruid: 'ravi', username: 'Ravi', userimage: null },
  mira: { useruid: 'mira', username: 'Mira', userimage: null },
};

export const stamped = (data) => ({ ...data, time: serverTimestamp() });

export const postBy = (person, changes = {}) =>
  stamped({
    ...person,
    caption: 'Morning walk',
    postimage: `http://127.0.0.1:4223/v0/b/demo/o/posts%2F${person.useruid}%2Fa.png?alt=media`,
    imagePath: `posts/${person.useruid}/a.png`,
    ...changes,
  });

/** Writes documents with the rules switched off. */
export const arrange = (env, documents) =>
  env.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    for (const [path, data] of Object.entries(documents)) await setDoc(doc(db, path), data);
  });

export const arrangePeople = (env) =>
  arrange(
    env,
    Object.fromEntries(
      Object.values(people).map((person) => [`users/${person.useruid}`, stamped(person)]),
    ),
  );
