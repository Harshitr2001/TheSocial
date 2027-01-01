import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:thesocial/data/chat_repository.dart';
import 'package:thesocial/data/group_repository.dart';
import 'package:thesocial/data/post_repository.dart';
import 'package:thesocial/data/user_repository.dart';
import 'package:thesocial/models/chat.dart';
import 'package:thesocial/models/reaction.dart';

import '../fakes.dart';

void main() {
  setUpAll(registerFallbacks);

  late FakeFirebaseFirestore db;
  setUp(() => db = FakeFirebaseFirestore());

  group('PostRepository', () {
    late MockImageRepository images;
    late PostRepository posts;

    setUp(() {
      images = MockImageRepository();
      posts = PostRepository(db, images);
      when(
        () => images.uploadPostImage(any(), any()),
      ).thenAnswer((_) async => (url: 'https://image', path: 'posts/asha/1.jpg'));
      when(() => images.delete(any())).thenAnswer((_) async {});
    });

    test('two posts with the same caption are kept apart', () async {
      await posts.create(asha, image: File('a.jpg'), caption: 'Hello');
      await posts.create(ravi, image: File('b.jpg'), caption: 'Hello');

      final feed = await posts.watchFeed(limit: 10).first;
      expect(feed.map((post) => post.author.name), unorderedEquals(['Asha', 'Ravi']));
    });

    test('the same comment can be written twice', () async {
      await posts.addComment(asha, 'p1', 'Nice');
      await posts.addComment(ravi, 'p1', 'Nice');
      expect(await posts.watchComments('p1').first, hasLength(2));
    });

    test('deleting a post also deletes its picture', () async {
      await posts.create(asha, image: File('a.jpg'), caption: 'Hello');
      await posts.delete((await posts.watchFeed(limit: 10).first).single);

      expect(await posts.watchFeed(limit: 10).first, isEmpty);
      verify(() => images.delete('posts/asha/1.jpg')).called(1);
    });

    test('a user has one like and one award per post', () async {
      await posts.like(asha, 'p1');
      await posts.like(asha, 'p1');
      await posts.giveAward(asha, 'p1', Reaction.hand);
      await posts.giveAward(asha, 'p1', Reaction.plane);

      expect(await posts.watchLikes('p1').first, hasLength(1));
      expect(await posts.watchAwards('p1').first, {'asha': Reaction.plane});

      await posts.unlike(asha, 'p1');
      await posts.removeAward(asha, 'p1');
      expect(await posts.watchLikes('p1').first, isEmpty);
      expect(await posts.watchAwards('p1').first, isEmpty);
    });
  });

  test('following writes both sides, unfollowing removes both', () async {
    final users = UserRepository(db);
    await users.follow(asha, ravi);
    expect((await users.watchFollowers('ravi').first).single.uid, 'asha');
    expect((await users.watchFollowings('asha').first).single.uid, 'ravi');

    await users.unfollow(me: 'asha', other: 'ravi');
    expect(await users.watchFollowers('ravi').first, isEmpty);
    expect(await users.watchFollowings('asha').first, isEmpty);
  });

  group('ChatRepository', () {
    late ChatRepository chats;
    final chatId = Chat.idFor('ravi', 'asha');

    setUp(() => chats = ChatRepository(db));

    test('both people share one chat id', () {
      expect(chatId, 'asha_ravi');
      expect(Chat.idFor('asha', 'ravi'), chatId);
    });

    test('deleting a chat hides it for one person until a new message arrives', () async {
      await chats.send(from: 'asha', to: 'ravi', text: 'Hi');
      await chats.clearFor('asha', chatId);
      expect(await chats.watchChats('asha').first, isEmpty);
      expect(await chats.watchChats('ravi').first, hasLength(1));

      await Future<void>.delayed(const Duration(milliseconds: 5));
      await chats.send(from: 'ravi', to: 'asha', text: 'Still there?');
      final chat = (await chats.watchChats('asha').first).single;
      final visible = await chats.watchMessages(chatId, after: chat.clearedAt['asha']).first;
      expect(visible.map((message) => message.text), ['Still there?']);
    });

    test('deleting the latest message takes it out of the chat list', () async {
      await chats.send(from: 'asha', to: 'ravi', text: 'Oops');
      final message = (await chats.watchMessages(chatId).first).single;
      await chats.deleteMessage(chatId, message.id, isLatest: true);

      expect(await chats.watchMessages(chatId).first, isEmpty);
      final chat = (await chats.watchChats('ravi').first).single;
      expect(chat.lastMessage, ChatRepository.deletedPreview);
    });
  });

  test('two groups can share a name, and the creator is a member', () async {
    final groups = GroupRepository(db);
    await groups.create(asha, 'Film night');
    await groups.create(ravi, 'Film night');

    final all = await groups.watchGroups().first;
    expect(all, hasLength(2));
    for (final group in all) {
      expect(await groups.watchIsMember(group.id, group.admin.uid).first, isTrue);
    }
  });
}
