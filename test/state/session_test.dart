import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:thesocial/data/auth_repository.dart';
import 'package:thesocial/data/user_repository.dart';
import 'package:thesocial/models/app_user.dart';
import 'package:thesocial/state/session.dart';

import '../fakes.dart';

class _FailingUserRepository extends Mock implements UserRepository {}

void main() {
  setUpAll(registerFallbacks);

  late UserRepository users;
  late MockImageRepository images;

  setUp(() {
    users = UserRepository(FakeFirebaseFirestore());
    images = MockImageRepository();
  });

  test('loads the profile of a stored login', () async {
    await users.create(asha);
    final auth = FakeAuthRepository(signedInAs: const Account(uid: 'asha'));
    final session = Session(auth, users, images);
    expect(session.status, SessionStatus.loading);
    await pumpEventQueue();
    expect(session.status, SessionStatus.signedIn);
    expect(session.me.name, 'Asha');

    await session.logOut();
    await pumpEventQueue();
    expect(session.status, SessionStatus.signedOut);
  });

  test('signing up saves the profile without the password', () async {
    final db = FakeFirebaseFirestore();
    final session = Session(FakeAuthRepository(), UserRepository(db), images);
    await pumpEventQueue();
    await session.signUp(email: 'nina@example.com', password: 'secret-1', name: 'Nina');

    expect(session.status, SessionStatus.signedIn);
    final saved = (await db.collection('users').doc('new').get()).data()!;
    expect(saved.keys, unorderedEquals(['useruid', 'username', 'userimage', 'time']));
  });

  test('a failed photo upload does not stop the sign-up', () async {
    when(
      () => images.uploadAvatar(any(), any()),
    ).thenThrow(FirebaseException(plugin: 'storage', code: 'unavailable'));
    final session = Session(FakeAuthRepository(), users, images);
    await pumpEventQueue();
    final photoSaved = await session.signUp(
      email: 'nina@example.com',
      password: 'secret-1',
      name: 'Nina',
      photo: File('a.jpg'),
    );
    expect(photoSaved, isFalse);
    expect(session.status, SessionStatus.signedIn);
  });

  test('a profile that cannot be loaded can be retried', () async {
    registerFallbackValue(asha);
    final failing = _FailingUserRepository();
    when(
      () => failing.find('asha'),
    ).thenThrow(FirebaseException(plugin: 'firestore', code: 'unavailable'));
    final auth = FakeAuthRepository(signedInAs: const Account(uid: 'asha'));
    final session = Session(auth, failing, images);
    await pumpEventQueue();
    expect(session.status, SessionStatus.failed);

    when(() => failing.find('asha')).thenAnswer((_) async => asha);
    await session.retry();
    expect(session.status, SessionStatus.signedIn);
  });

  group('profileFor a first login', () {
    test('uses the Google name and photo', () {
      const photo = 'https://lh3.googleusercontent.com/a/x';
      final AppUser user = profileFor(
        const Account(uid: 'g', displayName: ' Gita Rao ', photoUrl: photo),
      );
      expect((user.name, user.imageUrl), ('Gita Rao', photo));
    });

    test('falls back to the email, and ignores photos from elsewhere', () {
      final user = profileFor(
        const Account(uid: 'g', email: 'gita@example.com', photoUrl: 'https://tracker.example/a'),
      );
      expect((user.name, user.imageUrl), ('gita', null));
    });
  });
}
