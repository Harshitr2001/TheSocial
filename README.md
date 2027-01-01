# theSocial

A Flutter and Firebase social app: post photos, like, comment and give awards, follow people, and talk in
direct messages or group chats.

![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.12-0175C2?logo=dart&logoColor=white)
![Firebase Auth](https://img.shields.io/badge/Firebase-Auth-DD2C00?logo=firebase&logoColor=white)
![Cloud Firestore](https://img.shields.io/badge/Cloud-Firestore-DD2C00?logo=firebase&logoColor=white)
![Cloud Storage](https://img.shields.io/badge/Cloud-Storage-DD2C00?logo=firebase&logoColor=white)

| Landing | Feed | Comments |
| --- | --- | --- |
| ![Landing](screenshots/landing.png) | ![Feed](screenshots/feed.png) | ![Comments](screenshots/comments.png) |

## Features

- Sign up with email, with an optional profile photo, and log in. Google sign-in when a Firebase project is connected
- Live feed of photo posts from the camera or gallery. Edit the caption or delete your own posts
- Like and unlike, comment, and give one of five awards to a post
- Profiles with followers, followings and a grid of posts. Follow and unfollow
- Direct messages. Delete your own messages, or remove a chat from your list
- Group chats: create, join and leave, see the members, send text and stickers
- Security rules that decide on the server who may read and write what

## Screenshots

| My profile | Another user | New post | Awards |
| --- | --- | --- | --- |
| ![My profile](screenshots/my_profile.png) | ![Another user](screenshots/profile.png) | ![New post](screenshots/new_post.png) | ![Awards](screenshots/award.png) |

| Sign up | Chats | Direct message | Group chat |
| --- | --- | --- | --- |
| ![Sign up](screenshots/sign_up.png) | ![Chats](screenshots/chats.png) | ![Direct message](screenshots/chat.png) | ![Group chat](screenshots/group.png) |

The people are invented and the pictures are drawn by code.

## Tech stack

Flutter with Provider for dependencies and the session. Firebase Auth, Cloud Firestore and Cloud Storage, with
no server code of its own. The Firebase Emulator Suite runs all three locally. Runs on Android 7+ and iOS 15+.

## Run it locally

No Firebase account is needed: the app talks to emulators on your computer. You need:

| Tool | Version | Check with |
| --- | --- | --- |
| Flutter | 3.44 or newer | `flutter --version` |
| Node.js | 20 or newer | `node --version` |
| Java | 17 or newer, for the emulators and Android builds | `java -version` |
| Xcode or Android Studio | Current, for a simulator or emulator | `flutter doctor` |

If `java` is not found, set `JAVA_HOME` and add `$JAVA_HOME/bin` to `PATH` first.

1. Get the code and install both sets of packages.

   ```bash
   git clone https://github.com/Harshitr2001/TheSocial.git
   cd TheSocial
   flutter pub get
   npm --prefix tools ci
   cp .env.example .env
   ```

2. Start the emulators and leave them running. The first start downloads them.

   ```bash
   npm --prefix tools run emulators
   ```

3. In a second terminal, add the demo data. Run it again at any time to start over.

   ```bash
   npm --prefix tools run seed
   ```

4. Open an iOS simulator or Android emulator and run the app.

   ```bash
   flutter run --dart-define-from-file=.env
   ```

Log in with one of these. The password for each is `demo-pass-123`.

| Email | Name |
| --- | --- |
| `asha@example.com` | Asha Verma, has posts, chats and a group |
| `ravi@example.com` | Ravi Kumar |
| `mira@example.com` | Mira Joshi, admin of "Weekend walkers" |
| `leo@example.com` | Leo Dsouza, admin of "Film night" |

Browse the local data at http://127.0.0.1:4224. It is gone when the emulators stop. The ports are 4221 (Auth),
4222 (Firestore), 4223 (Storage), 4224 (UI) and 4225 (hub). A physical phone cannot reach the emulators.

`firebase-tools` is fixed at 14.27.0 because version 15 needs Java 21. Its warning about Java can be ignored.
The demo logins and data exist only in the emulators: the seed script has no setting for any other host.

## Connect a real Firebase project

1. In the [Firebase console](https://console.firebase.google.com) create a project. Turn on Authentication with
   Email/Password, Cloud Firestore and Cloud Storage.
2. Register an Android app with the package name `com.example.socioally` and an iOS app with the bundle id
   `com.example.thesocial`. To publish the app, choose ids of your own first.
3. Put the values from **Project settings** in `.env` and set `USE_EMULATORS=false`. If you prefer the command
   line, `flutterfire configure` registers the apps and writes the same values to `lib/firebase_options.dart`. Copy
   them to `.env`. The app does not read that file, so undo the other changes the command makes with
   `git restore android ios firebase.json`.
4. Deploy the rules and indexes. Without them the database is either closed or open to everyone.

   ```bash
   cd tools
   npx firebase login
   npx firebase deploy --config ../firebase.json --project YOUR_PROJECT_ID --only firestore,storage
   ```

**Google sign-in** works only with a real project, and its button stays hidden until it is set up:

1. Turn on the Google provider in Authentication and set `GOOGLE_WEB_CLIENT_ID` to its web client id.
2. Android: add your signing key's SHA-1 to the Android app in the Firebase console.
3. iOS: set `GOOGLE_IOS_CLIENT_ID` to the iOS client id, and add its reversed form
   (`com.googleusercontent.apps.…`) as a URL scheme in `ios/Runner/Info.plist`.

## Settings

Passed at build time with `--dart-define-from-file=.env`. They end up inside the app, so they are identifiers, not
secrets. The security rules protect the data. The app shows what is missing if a needed value is empty.

| Name | Needed | Purpose |
| --- | --- | --- |
| `USE_EMULATORS` | Always | `true` uses the local emulators. Refused in release builds |
| `FIREBASE_PROJECT_ID`, `FIREBASE_MESSAGING_SENDER_ID`, `FIREBASE_STORAGE_BUCKET` | Real project | The Firebase project |
| `FIREBASE_ANDROID_API_KEY`, `FIREBASE_ANDROID_APP_ID` | Real project, Android | The Android app |
| `FIREBASE_IOS_API_KEY`, `FIREBASE_IOS_APP_ID` | Real project, iOS | The iOS app |
| `GOOGLE_WEB_CLIENT_ID` | Google sign-in | Shows the Google button |
| `GOOGLE_IOS_CLIENT_ID` | Google sign-in, iOS | The iOS client |

## Project layout

```text
lib/
  config/       settings and Firebase start-up
  models/       plain data classes
  data/         repositories, the only code that talks to Firebase
  state/        the session: who is signed in
  screens/      landing, home, feed, profile, chat and group screens
  widgets/      shared parts: live data, avatars, sheets, message composer
firestore.rules, storage.rules   who may read and write what
tools/          emulators, demo data and rules tests (Node.js)
```

## Tests and checks

| Command | What it does |
| --- | --- |
| `flutter analyze` | Lints the Dart code |
| `flutter test` | Session, repositories, settings and the main screens, without Firebase |
| `npm --prefix tools test` | Security rules. Starts its own emulators, so stop yours first |
| `npm --prefix tools run test:running` | The same tests on emulators that are already running |
| `npm --prefix tools run lint` | Lints the tools |
| `flutter test integration_test --dart-define-from-file=.env` | Walks through the whole app on a simulator. Needs the emulators and fresh demo data |
| `flutter build apk --debug --dart-define-from-file=.env` | Builds the Android app |

## Known limits

- There is no password reset, email check, blocking or reporting, and no push notifications.
- A user's name and picture are copied into their posts, comments and messages, and there is no screen to change them.
- Deleting a post leaves its likes, comments and awards in the database, where the app no longer shows them.
- Chats show the latest 200 messages.
- Each visible post listens to its own likes, comments and awards. A very busy app would need stored counters.
- Anyone signed in can see and join any group.
- Release builds are signed with the debug key. Add your own before publishing.
