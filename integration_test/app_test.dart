import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:thesocial/app.dart';
import 'package:thesocial/config/app_config.dart';
import 'package:thesocial/config/firebase_setup.dart';

import 'helpers.dart';

/// Walks through the app against the local emulators with the demo data in place.
/// Run `npm run seed` first; the README has the full command.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const config = AppConfig(useEmulators: true);

  setUpAll(() => startFirebase(config));

  Future<void> start(WidgetTester tester) async {
    final dependencies = Dependencies.firebase(config, photoPicker: DrawnPhotoPicker());
    await dependencies.auth.logOut();
    await tester.pumpWidget(TheSocialApp(key: UniqueKey(), dependencies: dependencies));
    await tester.waitFor(find.text('Sign up with email'));
  }

  Future<void> logOut(WidgetTester tester) async {
    await tester.tapTooltip('My profile');
    await tester.tapTooltip('Log out');
    await tester.tapWhenReady(find.widgetWithText(FilledButton, 'Log out'));
    await tester.waitFor(find.text('Sign up with email'));
  }

  Finder inFirstPost(Finder finder) =>
      find.descendant(of: find.byType(Card).first, matching: finder);

  testWidgets('demo user looks around', (tester) async {
    await start(tester);
    await tester.capture('landing');
    await tester.tapText('Log in');
    await tester.typeIn('Email', 'asha@example.com');
    await tester.typeIn('Password', 'wrong-password');
    await tester.submitPassword('Log in');
    await tester.waitFor(find.text('The email or password is wrong.'));
    await tester.typeIn('Password', 'demo-pass-123');
    await tester.submitPassword('Log in');

    await tester.waitFor(find.textContaining('First light over the hills'));
    await tester.capture('feed');
    await tester.tapWhenReady(inFirstPost(find.bySemanticsLabel(RegExp('Comments'))));
    await tester.waitFor(find.textContaining('The east ridge'));
    await tester.capture('comments');
    await tester.tapAt(const Offset(200, 80));
    await tester.waitUntilGone(find.textContaining('The east ridge'));

    await tester.tapWhenReady(inFirstPost(find.text('Mira Joshi')));
    await tester.waitFor(find.text('Unfollow'));
    await tester.capture('profile');
    await tester.tapText('Message');
    await tester.waitFor(find.text('Deal. I will bring the coffee.'));
    await tester.capture('chat');
    await tester.pageBack();
    await tester.pumpFor(const Duration(seconds: 1));
    await tester.pageBack();
    await tester.pumpFor(const Duration(seconds: 1));

    await tester.tapTooltip('Chats');
    await tester.waitFor(find.text('Ravi Kumar'));
    await tester.capture('chats');
    await tester.tapText('Group chats');
    await tester.tapText('Weekend walkers');
    await tester.waitFor(find.text('3 members'));
    await tester.capture('group');
    await tester.pageBack();
    await tester.pumpFor(const Duration(seconds: 1));
    await tester.pageBack();
    await tester.pumpFor(const Duration(seconds: 1));

    await tester.tapTooltip('My profile');
    await tester.waitFor(find.text('asha@example.com'));
    await tester.capture('my_profile');
    await logOut(tester);
  });

  testWidgets('new user signs up, posts, follows, chats and joins a group', (tester) async {
    final email = 'nina${DateTime.now().millisecondsSinceEpoch}@example.com';
    await start(tester);

    await tester.tapText('Sign up with email');
    await tester.tapText('Add a photo (optional)');
    await tester.tapText('Gallery');
    await tester.waitFor(find.text('Change photo'));
    await tester.typeIn('Email', email);
    await tester.typeIn('Username', 'Nina Test');
    await tester.typeIn('Password', 'test-pass-123');
    await tester.capture('sign_up');
    await tester.submitPassword('Create account');
    await tester.waitFor(find.byTooltip('New post'));
    await tester.waitFor(find.textContaining('First light over the hills'));

    await tester.tapWhenReady(inFirstPost(find.byTooltip('Like')));
    await tester.waitFor(inFirstPost(find.byTooltip('Unlike')));
    await tester.tapWhenReady(inFirstPost(find.bySemanticsLabel(RegExp('Give an award'))));
    await tester.capture('award');
    await tester.tapText('On target');
    await tester.waitFor(inFirstPost(find.text('4')));

    await tester.tapWhenReady(inFirstPost(find.bySemanticsLabel(RegExp('Comments'))));
    await tester.typeIn('Add a comment', 'Beautiful light');
    await tester.tapTooltip('Send');
    await tester.waitFor(find.text('Beautiful light'));
    await tester.tapTooltip('Delete comment');
    await tester.tapText('Delete');
    await tester.waitUntilGone(find.text('Beautiful light'));
    await tester.tapAt(const Offset(200, 80));
    await tester.pumpFor(const Duration(seconds: 1));

    await tester.tapTooltip('New post');
    await tester.tapText('Gallery');
    await tester.waitFor(find.text('Share'));
    await tester.typeIn('Caption', 'Morning in the valley');
    await tester.capture('new_post');
    await tester.tapWhenReady(find.text('Share'));
    await tester.waitFor(inFirstPost(find.text('Morning in the valley')));

    await tester.tapTooltip('Post options');
    await tester.tapText('Edit caption');
    await tester.enterText(find.byType(TextFormField), 'Evening in the valley');
    await tester.tapText('Save');
    await tester.waitFor(find.text('Evening in the valley'));
    await tester.tapTooltip('Post options');
    await tester.tapText('Delete post');
    await tester.tapText('Delete');
    await tester.waitUntilGone(find.text('Evening in the valley'));

    await tester.tapWhenReady(inFirstPost(find.text('Mira Joshi')));
    await tester.tapText('Follow');
    await tester.waitFor(find.text('Unfollow'));
    await tester.tapText('Message');
    await tester.waitFor(find.text('No messages yet. Say hello.'));
    await tester.typeIn('Type a message', 'Hello Mira');
    await tester.tapTooltip('Send');
    await tester.waitFor(find.text('Hello Mira'));
    await tester.tapTooltip('Delete message');
    await tester.tapText('Delete');
    await tester.waitUntilGone(find.text('Hello Mira'));
    await tester.typeIn('Type a message', 'Hello again');
    await tester.tapTooltip('Send');
    await tester.waitFor(find.text('Hello again'));
    await tester.tapTooltip('Delete chat');
    await tester.tapText('Delete');
    await tester.waitFor(find.text('Unfollow'));
    await tester.tapText('Unfollow');
    await tester.waitFor(find.text('Follow'));
    await tester.pageBack();
    await tester.pumpFor(const Duration(seconds: 1));

    await tester.tapTooltip('Chats');
    await tester.waitFor(find.text('No chats yet'));
    await tester.tapText('Group chats');
    await tester.tapText('Film night');
    await tester.waitFor(find.text('You are not in this group'));
    await tester.tapText('Join group');
    await tester.waitFor(find.text('Votes for Friday, please.'));
    await tester.typeIn('Type a message', 'Friday works');
    await tester.tapTooltip('Send');
    await tester.waitFor(find.text('Friday works'));
    await tester.tapTooltip('Stickers');
    await tester.tapText('High five');
    await tester.waitFor(find.bySemanticsLabel('High five sticker'));
    await tester.tapTooltip('Leave group');
    await tester.tapText('Leave');
    await tester.waitFor(find.byTooltip('New group'));

    final groupName = 'Test group ${DateTime.now().millisecondsSinceEpoch}';
    await tester.tapTooltip('New group');
    await tester.typeIn('Group name', groupName);
    await tester.tapText('Create group');
    await tester.tapText(groupName);
    await tester.waitFor(find.text('1 member'));
    await tester.pageBack();
    await tester.pumpFor(const Duration(seconds: 1));
    await tester.pageBack();
    await tester.pumpFor(const Duration(seconds: 1));
    await logOut(tester);
  });
}
