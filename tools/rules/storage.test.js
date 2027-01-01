import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import { deleteObject, getBytes, ref, uploadBytes } from 'firebase/storage';
import { createEnvironment } from './helpers.js';

const png = { contentType: 'image/png' };
const bytes = (size = 16) => new Uint8Array(size);
let env;
const fileAs = (uid, path) => ref(env.authenticatedContext(uid).storage(), path);

before(async () => {
  env = await createEnvironment();
});
beforeEach(() => env.clearStorage());
after(() => env.cleanup());

describe('uploads', () => {
  test('a user uploads only to their own folders', async () => {
    await assertSucceeds(uploadBytes(fileAs('asha', 'posts/asha/a.png'), bytes(), png));
    await assertSucceeds(uploadBytes(fileAs('asha', 'avatars/asha/a.png'), bytes(), png));
    await assertFails(uploadBytes(fileAs('asha', 'posts/ravi/a.png'), bytes(), png));
    await assertFails(uploadBytes(fileAs('asha', 'other/a.png'), bytes(), png));
  });

  test('signed-out visitors can neither upload nor read', async () => {
    const storage = env.unauthenticatedContext().storage();
    await assertFails(uploadBytes(ref(storage, 'posts/asha/a.png'), bytes(), png));
    await assertSucceeds(uploadBytes(fileAs('asha', 'posts/asha/a.png'), bytes(), png));
    await assertFails(getBytes(ref(storage, 'posts/asha/a.png')));
  });

  test('only images under the size limit are accepted', async () => {
    await assertFails(
      uploadBytes(fileAs('asha', 'posts/asha/a.html'), bytes(), { contentType: 'text/html' }),
    );
    await assertFails(uploadBytes(fileAs('asha', 'posts/asha/big.png'), bytes(8 * 1024 * 1024), png));
  });

  test('only the owner deletes a file', async () => {
    await assertSucceeds(uploadBytes(fileAs('asha', 'posts/asha/a.png'), bytes(), png));
    await assertFails(deleteObject(fileAs('ravi', 'posts/asha/a.png')));
    await assertSucceeds(deleteObject(fileAs('asha', 'posts/asha/a.png')));
  });
});
