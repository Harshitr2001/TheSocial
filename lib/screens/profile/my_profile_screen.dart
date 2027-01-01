import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/session.dart';
import '../../widgets/two_tone_title.dart';
import '../home/log_out_button.dart';
import 'profile_view.dart';

class MyProfileScreen extends StatelessWidget {
  const MyProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = context.read<Session>();
    return Scaffold(
      appBar: AppBar(title: const TwoToneTitle('My', 'Profile'), actions: const [LogOutButton()]),
      body: ProfileView(user: session.me, email: session.email),
    );
  }
}
