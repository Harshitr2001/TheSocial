import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';

import 'config/app_config.dart';
import 'data/auth_repository.dart';
import 'data/chat_repository.dart';
import 'data/group_repository.dart';
import 'data/image_repository.dart';
import 'data/photo_picker.dart';
import 'data/post_repository.dart';
import 'data/user_repository.dart';
import 'screens/home/home_screen.dart';
import 'screens/landing/landing_screen.dart';
import 'screens/splash_screen.dart';
import 'state/session.dart';
import 'theme/app_theme.dart';

/// Everything the screens need from outside. Tests pass their own.
class Dependencies {
  const Dependencies({
    required this.config,
    required this.auth,
    required this.users,
    required this.images,
    required this.posts,
    required this.chats,
    required this.groups,
    required this.photoPicker,
  });

  factory Dependencies.firebase(AppConfig config, {PhotoPicker? photoPicker}) {
    final db = FirebaseFirestore.instance;
    final images = ImageRepository(FirebaseStorage.instance);
    return Dependencies(
      config: config,
      auth: AuthRepository(
        FirebaseAuth.instance,
        GoogleSignIn.instance,
        googleWebClientId: config.googleWebClientId,
        googleIosClientId: defaultTargetPlatform == TargetPlatform.iOS
            ? config.googleIosClientId
            : null,
      ),
      users: UserRepository(db),
      images: images,
      posts: PostRepository(db, images),
      chats: ChatRepository(db),
      groups: GroupRepository(db),
      photoPicker: photoPicker ?? PhotoPicker(),
    );
  }

  final AppConfig config;
  final AuthRepository auth;
  final UserRepository users;
  final ImageRepository images;
  final PostRepository posts;
  final ChatRepository chats;
  final GroupRepository groups;
  final PhotoPicker photoPicker;
}

class TheSocialApp extends StatelessWidget {
  const TheSocialApp({super.key, required this.dependencies});

  final Dependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider.value(value: dependencies.config),
        Provider.value(value: dependencies.users),
        Provider.value(value: dependencies.posts),
        Provider.value(value: dependencies.chats),
        Provider.value(value: dependencies.groups),
        Provider.value(value: dependencies.photoPicker),
        ChangeNotifierProvider(
          lazy: false,
          create: (_) => Session(dependencies.auth, dependencies.users, dependencies.images),
        ),
      ],
      child: MaterialApp(
        title: 'theSocial',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const _SessionGate(),
      ),
    );
  }
}

/// Shows the screen that fits the session: splash, landing or home.
class _SessionGate extends StatelessWidget {
  const _SessionGate();

  @override
  Widget build(BuildContext context) {
    final session = context.watch<Session>();
    return switch (session.status) {
      SessionStatus.loading => const SplashScreen(),
      SessionStatus.signedOut => const LandingScreen(),
      SessionStatus.failed => ProfileErrorScreen(
        error: session.error!,
        onRetry: session.retry,
        onLogOut: session.logOut,
      ),
      SessionStatus.signedIn => HomeScreen(key: ValueKey(session.me.uid)),
    };
  }
}
