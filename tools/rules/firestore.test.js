import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds } from '@firebase/rules-unit-testing';
import {
  addDoc,
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  query,
  serverTimestamp,
  setDoc,
  updateDoc,
  where,
  writeBatch,
} from 'firebase/firestore';
import { arrange, arrangePeople, createEnvironment, people, postBy, stamped } from './helpers.js';

const { asha, ravi, mira } = people;
let env;
const as = (person) => env.authenticatedContext(person.useruid).firestore();

before(async () => {
  env = await createEnvironment();
});
beforeEach(async () => {
  await env.clearFirestore();
  await arrangePeople(env);
});
after(() => env.cleanup());

describe('signed out', () => {
  test('cannot read profiles, posts or groups', async () => {
    const db = env.unauthenticatedContext().firestore();
    await assertFails(getDoc(doc(db, 'users/asha')));
    await assertFails(getDocs(collection(db, 'posts')));
    await assertFails(getDocs(collection(db, 'chatrooms')));
  });
});

describe('profiles', () => {
  test('a user creates only their own profile', async () => {
    const nina = { useruid: 'nina', username: 'Nina', userimage: null };
    await assertFails(setDoc(doc(as(asha), 'users/nina'), stamped(nina)));
    await assertSucceeds(setDoc(doc(as(nina), 'users/nina'), stamped(nina)));
  });

  test('a user edits only their own profile', async () => {
    await assertFails(updateDoc(doc(as(ravi), 'users/asha'), { username: 'Hacked' }));
    await assertSucceeds(updateDoc(doc(as(asha), 'users/asha'), { username: 'Asha R' }));
  });

  test('a profile never stores a password or email', async () => {
    const nina = { useruid: 'nina', username: 'Nina', userimage: null };
    await assertFails(setDoc(doc(as(nina), 'users/nina'), stamped({ ...nina, userpassword: 'x' })));
    await assertFails(updateDoc(doc(as(asha), 'users/asha'), { useremail: 'a@example.com' }));
  });

  test('nobody can delete a profile', async () => {
    await assertFails(deleteDoc(doc(as(ravi), 'users/asha')));
    await assertFails(deleteDoc(doc(as(asha), 'users/asha')));
  });

  test('a picture must be an upload of the same user', async () => {
    const avatar = (uid) => `https://firebasestorage.googleapis.com/v0/b/x/o/avatars%2F${uid}%2Fa.png?alt=media`;
    await assertSucceeds(updateDoc(doc(as(asha), 'users/asha'), { userimage: avatar('asha') }));
    await assertFails(updateDoc(doc(as(asha), 'users/asha'), { userimage: avatar('ravi') }));
    await assertFails(updateDoc(doc(as(asha), 'users/asha'), { userimage: 'https://tracker.example/a.png' }));
  });
});

describe('following', () => {
  const follow = (db, from, to, listed = from) => {
    const batch = writeBatch(db);
    batch.set(doc(db, `users/${to.useruid}/followers/${from.useruid}`), stamped(listed));
    batch.set(doc(db, `users/${from.useruid}/followings/${to.useruid}`), stamped(to));
    return batch.commit();
  };

  test('a user follows and unfollows for themselves', async () => {
    const db = as(asha);
    await assertSucceeds(follow(db, asha, ravi));
    const batch = writeBatch(db);
    batch.delete(doc(db, 'users/ravi/followers/asha'));
    batch.delete(doc(db, 'users/asha/followings/ravi'));
    await assertSucceeds(batch.commit());
  });

  test('rejects follows for someone else, of yourself, or under another name', async () => {
    await assertFails(follow(as(mira), asha, ravi));
    await assertFails(follow(as(asha), asha, asha));
    await assertFails(follow(as(asha), asha, ravi, { ...asha, username: 'Mira' }));
  });

  test('rejects half a follow', async () => {
    await assertFails(setDoc(doc(as(asha), 'users/ravi/followers/asha'), stamped(asha)));
  });
});

describe('posts', () => {
  beforeEach(() => arrange(env, { 'posts/p1': postBy(asha) }));

  test('a user posts only as themselves', async () => {
    await assertSucceeds(addDoc(collection(as(ravi), 'posts'), postBy(ravi)));
    await assertFails(addDoc(collection(as(ravi), 'posts'), postBy(asha)));
    await assertFails(addDoc(collection(as(ravi), 'posts'), postBy(ravi, { username: 'Asha' })));
  });

  test('rejects short captions and pictures from elsewhere', async () => {
    await assertFails(addDoc(collection(as(ravi), 'posts'), postBy(ravi, { caption: '  a  ' })));
    await assertFails(
      addDoc(collection(as(ravi), 'posts'), postBy(ravi, { postimage: 'https://tracker.example/a.png' })),
    );
  });

  test('only the author edits the caption, and nothing else', async () => {
    await assertSucceeds(updateDoc(doc(as(asha), 'posts/p1'), { caption: 'Evening walk' }));
    await assertFails(updateDoc(doc(as(ravi), 'posts/p1'), { caption: 'Evening walk' }));
    await assertFails(updateDoc(doc(as(asha), 'posts/p1'), { useruid: 'ravi' }));
  });

  test('only the author deletes a post', async () => {
    await assertFails(deleteDoc(doc(as(ravi), 'posts/p1')));
    await assertSucceeds(deleteDoc(doc(as(asha), 'posts/p1')));
  });

  test('a user likes and unlikes only as themselves', async () => {
    await assertSucceeds(setDoc(doc(as(ravi), 'posts/p1/likes/ravi'), stamped(ravi)));
    await assertFails(setDoc(doc(as(ravi), 'posts/p1/likes/mira'), stamped(mira)));
    await assertFails(deleteDoc(doc(as(mira), 'posts/p1/likes/ravi')));
    await assertSucceeds(deleteDoc(doc(as(ravi), 'posts/p1/likes/ravi')));
  });

  test('only the author deletes a comment, and comments cannot be edited', async () => {
    const comment = doc(as(ravi), 'posts/p1/comments/c1');
    await assertSucceeds(setDoc(comment, stamped({ ...ravi, comment: 'Lovely' })));
    await assertFails(setDoc(doc(as(mira), 'posts/p1/comments/c2'), stamped({ ...ravi, comment: 'Fake' })));
    await assertFails(updateDoc(comment, { comment: 'Changed' }));
    await assertFails(deleteDoc(doc(as(mira), 'posts/p1/comments/c1')));
    await assertSucceeds(deleteDoc(comment));
  });

  test('a user gives one known award, as themselves', async () => {
    const award = (kind, uid) => stamped({ award: kind, useruid: uid });
    await assertSucceeds(setDoc(doc(as(ravi), 'posts/p1/rewards/ravi'), award('sunflower', 'ravi')));
    await assertSucceeds(setDoc(doc(as(ravi), 'posts/p1/rewards/ravi'), award('plane', 'ravi')));
    await assertFails(setDoc(doc(as(ravi), 'posts/p1/rewards/ravi'), award('diamond', 'ravi')));
    await assertFails(setDoc(doc(as(ravi), 'posts/p1/rewards/mira'), award('plane', 'mira')));
  });
});

describe('direct chats', () => {
  const send = (db, chatId, from, participants) => {
    const batch = writeBatch(db);
    batch.set(doc(db, `chats/${chatId}`), {
      participants,
      lastMessage: 'Hello',
      lastFrom: from,
      updatedAt: serverTimestamp(),
    });
    batch.set(doc(collection(db, `chats/${chatId}/messages`)), stamped({ message: 'Hello', from }));
    return batch.commit();
  };

  test('a participant starts a chat, an outsider cannot', async () => {
    await assertSucceeds(send(as(asha), 'asha_ravi', 'asha', ['asha', 'ravi']));
    await assertFails(send(as(mira), 'asha_ravi', 'mira', ['asha', 'ravi']));
    await assertFails(send(as(mira), 'mira_ravi', 'ravi', ['mira', 'ravi']));
    await assertFails(send(as(mira), 'ghost_mira', 'mira', ['ghost', 'mira']));
    await assertFails(send(as(mira), 'asha_mira', 'mira', ['mira', 'ravi']));
  });

  describe('once started', () => {
    beforeEach(() =>
      arrange(env, {
        'chats/asha_ravi': {
          participants: ['asha', 'ravi'],
          lastMessage: 'Hello',
          lastFrom: 'asha',
          updatedAt: serverTimestamp(),
        },
        'chats/asha_ravi/messages/m1': stamped({ message: 'Hello', from: 'asha' }),
      }),
    );

    test('only participants read it', async () => {
      await assertSucceeds(getDocs(collection(as(ravi), 'chats/asha_ravi/messages')));
      await assertFails(getDocs(collection(as(mira), 'chats/asha_ravi/messages')));
      await assertFails(getDoc(doc(as(mira), 'chats/asha_ravi')));
    });

    test('a user lists their own chats only', async () => {
      const chatsOf = (db, uid) =>
        getDocs(query(collection(db, 'chats'), where('participants', 'array-contains', uid)));
      await assertSucceeds(chatsOf(as(ravi), 'ravi'));
      await assertFails(chatsOf(as(mira), 'ravi'));
      await assertFails(getDocs(collection(as(ravi), 'chats')));
    });

    test('only the sender deletes a message', async () => {
      await assertFails(deleteDoc(doc(as(ravi), 'chats/asha_ravi/messages/m1')));
      await assertSucceeds(deleteDoc(doc(as(asha), 'chats/asha_ravi/messages/m1')));
    });

    test('a user clears a chat for themselves only', async () => {
      const clear = (db, uid) =>
        updateDoc(doc(db, 'chats/asha_ravi'), { [`clearedAt.${uid}`]: serverTimestamp() });
      await assertSucceeds(clear(as(ravi), 'ravi'));
      await assertSucceeds(clear(as(asha), 'asha'));
      await assertFails(clear(as(ravi), 'asha'));
      await assertFails(clear(as(mira), 'mira'));
    });

    test('participants cannot be changed', async () => {
      await assertFails(updateDoc(doc(as(ravi), 'chats/asha_ravi'), { participants: ['mira', 'ravi'] }));
    });
  });
});

describe('group chats', () => {
  const room = stamped({ ...asha, roomname: 'Book club' });

  beforeEach(() =>
    arrange(env, {
      'chatrooms/g1': room,
      'chatrooms/g1/members/asha': stamped(asha),
      'chatrooms/g1/messages/m1': stamped({ ...asha, message: 'Welcome' }),
    }),
  );

  test('a user creates a group and joins it in one write', async () => {
    const db = as(ravi);
    const batch = writeBatch(db);
    batch.set(doc(db, 'chatrooms/g2'), stamped({ ...ravi, roomname: 'Cricket' }));
    batch.set(doc(db, 'chatrooms/g2/members/ravi'), stamped(ravi));
    await assertSucceeds(batch.commit());
  });

  test('a group cannot be taken over', async () => {
    await assertFails(setDoc(doc(as(ravi), 'chatrooms/g1'), stamped({ ...ravi, roomname: 'Book club' })));
  });

  test('only members read messages and the member list', async () => {
    await assertSucceeds(getDocs(collection(as(asha), 'chatrooms/g1/messages')));
    await assertFails(getDocs(collection(as(ravi), 'chatrooms/g1/messages')));
    await assertFails(getDocs(collection(as(ravi), 'chatrooms/g1/members')));
    await assertSucceeds(getDoc(doc(as(ravi), 'chatrooms/g1/members/ravi')));
  });

  test('a user joins for themselves, then can take part', async () => {
    await assertFails(setDoc(doc(as(ravi), 'chatrooms/g1/members/mira'), stamped(mira)));
    await assertFails(addDoc(collection(as(ravi), 'chatrooms/g1/messages'), stamped({ ...ravi, message: 'Hi' })));
    await assertSucceeds(setDoc(doc(as(ravi), 'chatrooms/g1/members/ravi'), stamped(ravi)));
    await assertSucceeds(
      addDoc(collection(as(ravi), 'chatrooms/g1/messages'), stamped({ ...ravi, message: 'Hi' })),
    );
  });

  test('a message is text or a known sticker, never both', async () => {
    const send = (body) => addDoc(collection(as(asha), 'chatrooms/g1/messages'), stamped({ ...asha, ...body }));
    await assertSucceeds(send({ sticker: 'hand' }));
    await assertFails(send({ sticker: 'https://tracker.example/a.png' }));
    await assertFails(send({ sticker: 'hand', message: 'Hi' }));
    await assertFails(send({}));
  });

  test('members remove only themselves', async () => {
    await arrange(env, { 'chatrooms/g1/members/ravi': stamped(ravi) });
    await assertFails(deleteDoc(doc(as(ravi), 'chatrooms/g1/members/asha')));
    await assertSucceeds(deleteDoc(doc(as(ravi), 'chatrooms/g1/members/ravi')));
  });
});
