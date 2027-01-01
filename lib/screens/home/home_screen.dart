import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/session.dart';
import '../../widgets/user_avatar.dart';
import '../chat/chat_list_screen.dart';
import '../feed/feed_screen.dart';
import '../profile/my_profile_screen.dart';

/// The three main tabs. Swipe between them or use the bar.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final me = context.watch<Session>().me;
    return Scaffold(
      body: PageView(
        controller: _pages,
        onPageChanged: (index) => setState(() => _index = index),
        children: const [FeedScreen(), ChatListScreen(), MyProfileScreen()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
        onDestinationSelected: _pages.jumpToPage,
        destinations: [
          const NavigationDestination(icon: Icon(Icons.home_rounded, size: 30), label: 'Feed'),
          const NavigationDestination(icon: Icon(Icons.message_rounded, size: 26), label: 'Chats'),
          NavigationDestination(icon: UserAvatar(me, radius: 15), label: 'My profile'),
        ],
      ),
    );
  }
}
