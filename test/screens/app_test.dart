import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thesocial/app.dart';
import 'package:thesocial/config/app_config.dart';
import 'package:thesocial/data/auth_repository.dart';
import 'package:thesocial/models/app_user.dart';

import '../fakes.dart';

Future<FakeFirebaseFirestore> _databaseWithPosts() async {
  final db = FakeFirebaseFirestore();
  for (final user in [asha, ravi]) {
    await db.doc('users/${user.uid}').set({...user.toMap(), 'time': Timestamp.now()});
    await db.doc('posts/by-${user.uid}').set({
      ...user.toMap(),
      'caption': 'Post by ${user.name}',
      'postimage': 'https://image.example/a.png',
      'time': Timestamp.now(),
    });
  }
  return db;
}

Future<void> _openFeed(WidgetTester tester, FakeFirebaseFirestore db) async {
  tester.view
    ..physicalSize = const Size(390, 1400)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final auth = FakeAuthRepository(signedInAs: const Account(uid: 'asha'));
  await tester.pumpWidget(
    TheSocialApp(
      dependencies: fakeDependencies(auth: auth, db: db),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _inPostBy(AppUser user, Finder finder) => find.descendant(
  of: find.ancestor(of: find.text('Post by ${user.name}'), matching: find.byType(Card)),
  matching: finder,
);

void main() {
  group('landing', () {
    Future<FakeAuthRepository> openLanding(
      WidgetTester tester, {
      AppConfig config = const AppConfig(useEmulators: true),
    }) async {
      final auth = FakeAuthRepository();
      final dependencies = fakeDependencies(auth: auth, config: config);
      await tester.pumpWidget(TheSocialApp(dependencies: dependencies));
      await tester.pumpAndSettle();
      return auth;
    }

    testWidgets('hides Google sign-in without a real project', (tester) async {
      await openLanding(tester);
      expect(find.text('Log in'), findsOneWidget);
      expect(find.text('Continue with Google'), findsNothing);
    });

    testWidgets('shows Google sign-in when it is configured', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      await openLanding(
        tester,
        config: const AppConfig(useEmulators: false, googleWebClientId: 'web'),
      );
      expect(find.text('Continue with Google'), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('checks the form, shows a failed login, then opens the feed', (tester) async {
      final auth = await openLanding(tester);
      await tester.tap(find.text('Log in'));
      await tester.pumpAndSettle();
      final submit = find.widgetWithText(FilledButton, 'Log in');

      await tester.tap(submit);
      await tester.pump();
      expect(find.text('Enter a valid email address'), findsOneWidget);
      expect(auth.calls, isEmpty);

      await tester.enterText(find.byType(TextFormField).first, 'asha@example.com');
      await tester.enterText(find.byType(TextFormField).last, 'wrong');
      auth.nextError = FirebaseException(plugin: 'auth', code: 'wrong-password');
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('The email or password is wrong.'), findsOneWidget);

      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(find.text('No posts yet'), findsOneWidget);
    });
  });

  group('feed', () {
    testWidgets('offers post options on my own posts only', (tester) async {
      await _openFeed(tester, await _databaseWithPosts());
      final options = find.byTooltip('Post options');
      expect(_inPostBy(asha, options), findsOneWidget);
      expect(_inPostBy(ravi, options), findsNothing);
    });

    testWidgets('likes and unlikes a post', (tester) async {
      await _openFeed(tester, await _databaseWithPosts());
      await tester.tap(_inPostBy(ravi, find.byTooltip('Like')));
      await tester.pumpAndSettle();
      expect(_inPostBy(ravi, find.byTooltip('Unlike')), findsOneWidget);
      expect(_inPostBy(ravi, find.text('1')), findsOneWidget);

      await tester.tap(_inPostBy(ravi, find.byTooltip('Unlike')));
      await tester.pumpAndSettle();
      expect(_inPostBy(ravi, find.byTooltip('Like')), findsOneWidget);
    });

    testWidgets('asks before deleting a post', (tester) async {
      final db = await _databaseWithPosts();
      await _openFeed(tester, db);
      await tester.tap(find.byTooltip('Post options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete post'));
      await tester.pumpAndSettle();
      expect((await db.doc('posts/by-asha').get()).exists, isTrue);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Post by Asha'), findsNothing);
    });
  });
}
