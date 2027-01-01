import { initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { doc, setDoc, setLogLevel, Timestamp } from 'firebase/firestore';
import { getDownloadURL, ref, uploadBytes } from 'firebase/storage';
import { chats, follows, groups, password, posts, users } from './demo_data.js';

/**
 * Fills the local Firebase emulators with demo data, replacing what is there.
 *
 * The hosts and the project id are fixed here on purpose: a `demo-` project has no cloud
 * resources, so this script cannot reach a real Firebase project.
 */
const projectId = 'demo-thesocial';
const host = '127.0.0.1';
const ports = { auth: 4221, firestore: 4222, storage: 4223 };

const minutesAgo = (minutes) => Timestamp.fromMillis(Date.now() - minutes * 60_000);

async function callAuth(method, path, body) {
  const response = await fetch(`http://${host}:${ports.auth}${path}`, {
    method,
    headers: { Authorization: 'Bearer owner', 'Content-Type': 'application/json' },
    body: body && JSON.stringify(body),
  });
  if (!response.ok) throw new Error(`Auth emulator: ${response.status} ${await response.text()}`);
}

async function createLogins() {
  await callAuth('DELETE', `/emulator/v1/projects/${projectId}/accounts`);
  for (const { uid, email } of users) {
    const path = `/identitytoolkit.googleapis.com/v1/projects/${projectId}/accounts`;
    await callAuth('POST', path, { localId: uid, email, password });
  }
}

async function seedContent(context) {
  const db = context.firestore();
  const storage = context.storage(`gs://${projectId}.appspot.com`);
  const write = (path, data) => setDoc(doc(db, path), data);
  const upload = async (path, bytes) => {
    const file = ref(storage, path);
    await uploadBytes(file, bytes, { contentType: 'image/png' });
    return getDownloadURL(file);
  };

  const profiles = {};
  for (const { uid, username, picture } of users) {
    const userimage = await upload(`avatars/${uid}/demo.png`, picture());
    profiles[uid] = { useruid: uid, username, userimage };
    await write(`users/${uid}`, { ...profiles[uid], time: minutesAgo(60 * 24 * 30) });
  }

  for (const [follower, followed] of follows) {
    const time = minutesAgo(60 * 24 * 7);
    await write(`users/${followed}/followers/${follower}`, { ...profiles[follower], time });
    await write(`users/${follower}/followings/${followed}`, { ...profiles[followed], time });
  }

  for (const [index, post] of posts.entries()) {
    const path = `posts/demopost${index + 1}`;
    const imagePath = `posts/${post.author}/demo${index + 1}.png`;
    const postedAt = post.hoursAgo * 60;
    await write(path, {
      ...profiles[post.author],
      caption: post.caption,
      imagePath,
      postimage: await upload(imagePath, post.picture()),
      time: minutesAgo(postedAt),
    });
    for (const [i, uid] of post.likes.entries()) {
      await write(`${path}/likes/${uid}`, { ...profiles[uid], time: minutesAgo(postedAt - 10 - i) });
    }
    for (const [i, [uid, comment]] of post.comments.entries()) {
      const time = minutesAgo(postedAt - 20 - i * 5);
      await write(`${path}/comments/demo${i + 1}`, { ...profiles[uid], comment, time });
    }
    for (const [uid, award] of Object.entries(post.awards)) {
      await write(`${path}/rewards/${uid}`, { useruid: uid, award, time: minutesAgo(postedAt - 30) });
    }
  }

  for (const [index, { between, messages }] of chats.entries()) {
    const participants = [...between].sort();
    const path = `chats/${participants.join('_')}`;
    const sentAt = (i) => minutesAgo(30 + index * 200 + (messages.length - i) * 4);
    for (const [i, [from, message]] of messages.entries()) {
      await write(`${path}/messages/demo${i + 1}`, { from, message, time: sentAt(i) });
    }
    const [lastFrom, lastMessage] = messages.at(-1);
    await write(path, { participants, lastFrom, lastMessage, updatedAt: sentAt(messages.length - 1) });
  }

  for (const [index, { name, members, messages }] of groups.entries()) {
    const path = `chatrooms/demogroup${index + 1}`;
    const time = minutesAgo(60 * 24 * (5 + index));
    await write(path, { ...profiles[members[0]], roomname: name, time });
    for (const uid of members) await write(`${path}/members/${uid}`, { ...profiles[uid], time });
    for (const [i, [uid, body]] of messages.entries()) {
      await write(`${path}/messages/demo${i + 1}`, {
        ...profiles[uid],
        ...(typeof body === 'string' ? { message: body } : body),
        time: minutesAgo(90 + (messages.length - i) * 3),
      });
    }
  }
}

async function main() {
  setLogLevel('error');
  const env = await initializeTestEnvironment({
    projectId,
    firestore: { host, port: ports.firestore },
    storage: { host, port: ports.storage },
  });
  try {
    await env.clearFirestore();
    await env.clearStorage();
    await createLogins();
    await env.withSecurityRulesDisabled(seedContent);
  } finally {
    await env.cleanup();
  }
  console.log(`Seeded ${users.length} users and ${posts.length} posts. Password for every login: ${password}`);
  for (const { username, email } of users) console.log(`  ${email}  (${username})`);
}

main().catch((error) => {
  console.error('Seeding failed. Are the emulators running? Start them with: npm run emulators');
  console.error(error.message);
  process.exitCode = 1;
});
