import 'dart:async';
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:mocktail/mocktail.dart';
import 'package:thesocial/app.dart';
import 'package:thesocial/config/app_config.dart';
import 'package:thesocial/data/auth_repository.dart';
import 'package:thesocial/data/chat_repository.dart';
import 'package:thesocial/data/group_repository.dart';
import 'package:thesocial/data/image_repository.dart';
import 'package:thesocial/data/photo_picker.dart';
import 'package:thesocial/data/post_repository.dart';
import 'package:thesocial/data/user_repository.dart';
import 'package:thesocial/models/app_user.dart';

const asha = AppUser(uid: 'asha', name: 'Asha');
const ravi = AppUser(uid: 'ravi', name: 'Ravi');

class MockImageRepository extends Mock implements ImageRepository {}

class MockPhotoPicker extends Mock implements PhotoPicker {}

/// Keeps one password per email in memory.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.signedInAs});

  Account? signedInAs;
  final _changes = StreamController<Account?>.broadcast();
  final List<String> calls = [];
  Exception? nextError;

  @override
  bool get isSignedIn => signedInAs != null;

  @override
  Stream<Account?> get accountChanges async* {
    yield signedInAs;
    yield* _changes.stream;
  }

  void _set(Account? account) {
    signedInAs = account;
    _changes.add(account);
  }

  void _throwIfAsked() {
    final error = nextError;
    nextError = null;
    if (error != null) throw error;
  }

  @override
  Future<void> dropStaleLogin() async {}

  @override
  Future<Account> register(String email, String password) async {
    _throwIfAsked();
    calls.add('register $email');
    final account = Account(uid: 'new', email: email);
    _set(account);
    return account;
  }

  @override
  Future<void> logIn(String email, String password) async {
    _throwIfAsked();
    calls.add('logIn $email');
    _set(Account(uid: email.split('@').first, email: email));
  }

  @override
  Future<void> logInWithGoogle() async => calls.add('google');

  @override
  Future<void> logOut() async => _set(null);

  @override
  String? get googleIosClientId => null;

  @override
  String? get googleWebClientId => null;
}

Dependencies fakeDependencies({
  required FakeAuthRepository auth,
  FakeFirebaseFirestore? db,
  ImageRepository? images,
  PhotoPicker? photoPicker,
  AppConfig config = const AppConfig(useEmulators: true),
}) {
  final firestore = db ?? FakeFirebaseFirestore();
  final imageRepository = images ?? MockImageRepository();
  return Dependencies(
    config: config,
    auth: auth,
    users: UserRepository(firestore),
    images: imageRepository,
    posts: PostRepository(firestore, imageRepository),
    chats: ChatRepository(firestore),
    groups: GroupRepository(firestore),
    photoPicker: photoPicker ?? MockPhotoPicker(),
  );
}

void registerFallbacks() => registerFallbackValue(File('unused'));
