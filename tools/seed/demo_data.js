import { avatar, city, cups, hills, sea } from './pictures.js';

/** Invented people. Uids have no underscore because chat ids join two of them with one. */
export const users = [
  {
    uid: 'demoasha',
    username: 'Asha Verma',
    email: 'asha@example.com',
    picture: () => avatar({ background: [255, 202, 97], skin: [198, 134, 94], hair: [45, 32, 32], shirt: [0, 150, 200] }),
  },
  {
    uid: 'demoravi',
    username: 'Ravi Kumar',
    email: 'ravi@example.com',
    picture: () => avatar({ background: [120, 200, 190], skin: [160, 105, 72], hair: [25, 25, 30], shirt: [240, 100, 90] }),
  },
  {
    uid: 'demomira',
    username: 'Mira Joshi',
    email: 'mira@example.com',
    picture: () => avatar({ background: [240, 140, 130], skin: [222, 165, 125], hair: [90, 50, 35], shirt: [250, 240, 220] }),
  },
  {
    uid: 'demoleo',
    username: 'Leo Dsouza',
    email: 'leo@example.com',
    picture: () => avatar({ background: [130, 160, 220], skin: [235, 190, 150], hair: [150, 95, 45], shirt: [50, 60, 90] }),
  },
];

export const password = 'demo-pass-123';

/** `hoursAgo` keeps the order of the feed steady. */
export const posts = [
  {
    author: 'demomira',
    caption: 'First light over the hills. Worth the 5 am alarm.',
    hoursAgo: 2,
    picture: () =>
      hills({ top: [255, 170, 110], bottom: [255, 225, 170], sun: [255, 250, 225], sunAt: [0.68, 0.3], far: [190, 130, 130], near: [50, 45, 75] }),
    likes: ['demoasha', 'demoravi', 'demoleo'],
    comments: [
      ['demoasha', 'Those colours! Which trail is this?'],
      ['demomira', 'The east ridge. Come along next week.'],
      ['demoravi', 'Count me in too.'],
    ],
    awards: { demoasha: 'sunflower', demoravi: 'sunflower', demoleo: 'hand' },
  },
  {
    author: 'demoravi',
    caption: 'Late one at the office, but the view helps.',
    hoursAgo: 9,
    picture: () => city({ top: [20, 20, 55], bottom: [90, 60, 110], building: [35, 40, 70], light: [255, 215, 130] }),
    likes: ['demoasha', 'demomira'],
    comments: [['demoleo', 'Go home, Ravi.']],
    awards: { demoleo: 'task' },
  },
  {
    author: 'demoasha',
    caption: 'Two flat whites and a long catch-up.',
    hoursAgo: 27,
    picture: () => cups({ table: [150, 105, 75], saucer: [90, 165, 170], coffee: [105, 62, 38] }),
    likes: ['demomira'],
    comments: [['demomira', 'Same time next month?']],
    awards: { demomira: 'hand' },
  },
  {
    author: 'demoleo',
    caption: 'Last swim of the trip.',
    hoursAgo: 50,
    picture: () =>
      sea({ top: [60, 50, 110], bottom: [255, 150, 100], sun: [255, 220, 130], water: [35, 80, 120], foam: [120, 160, 190] }),
    likes: ['demoasha', 'demoravi'],
    comments: [],
    awards: { demoasha: 'plane' },
  },
  {
    author: 'demoasha',
    caption: 'Night walk. No phones, mostly.',
    hoursAgo: 75,
    picture: () =>
      hills({ top: [15, 20, 50], bottom: [60, 80, 130], sun: [240, 240, 220], sunAt: [0.28, 0.2], far: [55, 70, 115], near: [12, 16, 35] }),
    likes: ['demoleo'],
    comments: [],
    awards: {},
  },
];

export const follows = [
  ['demoasha', 'demomira'],
  ['demoasha', 'demoravi'],
  ['demoravi', 'demoasha'],
  ['demomira', 'demoasha'],
  ['demoleo', 'demoasha'],
  ['demoleo', 'demomira'],
];

/** Messages are [sender, text], oldest first. */
export const chats = [
  {
    between: ['demoasha', 'demomira'],
    messages: [
      ['demomira', 'Are you free on Saturday morning?'],
      ['demoasha', 'I am. Hills again?'],
      ['demomira', 'Yes, but a later start this time.'],
      ['demoasha', 'Deal. I will bring the coffee.'],
    ],
  },
  {
    between: ['demoasha', 'demoravi'],
    messages: [
      ['demoravi', 'Did the photos from Sunday come out?'],
      ['demoasha', 'A few good ones. Posting them tonight.'],
    ],
  },
];

/** The first member created the group. Messages are [sender, text] or [sender, { sticker }]. */
export const groups = [
  {
    name: 'Weekend walkers',
    members: ['demomira', 'demoasha', 'demoravi'],
    messages: [
      ['demomira', 'Meeting point is the old gate, 7:30.'],
      ['demoravi', 'Can we say 8?'],
      ['demoasha', 'Seconded.'],
      ['demomira', 'Fine, 8 it is.'],
      ['demoravi', { sticker: 'hand' }],
    ],
  },
  {
    name: 'Film night',
    members: ['demoleo', 'demoravi'],
    messages: [['demoleo', 'Votes for Friday, please.']],
  },
];
