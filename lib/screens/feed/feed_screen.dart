import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

import '../../data/post_repository.dart';
import '../../models/post.dart';
import '../../theme/app_colors.dart';
import '../../widgets/empty_notice.dart';
import '../../widgets/photo_source_sheet.dart';
import '../../widgets/stream_view.dart';
import '../../widgets/two_tone_title.dart';
import 'new_post_screen.dart';
import 'post_card.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> with AutomaticKeepAliveClientMixin {
  static const _pageSize = 20;

  StreamSubscription<List<Post>>? _subscription;
  List<Post>? _posts;
  Object? _error;
  int _limit = _pageSize;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _listen() {
    _subscription?.cancel();
    _subscription = context
        .read<PostRepository>()
        .watchFeed(limit: _limit)
        .listen(
          (posts) => setState(() {
            _posts = posts;
            _error = null;
          }),
          onError: (Object error) => setState(() => _error = error),
        );
  }

  void _retry() {
    setState(() => _error = null);
    _listen();
  }

  bool _loadMoreNearEnd(ScrollNotification scroll) {
    final mayHaveMore = (_posts?.length ?? 0) == _limit;
    if (mayHaveMore && scroll.metrics.extentAfter < 600) {
      _limit += _pageSize;
      _listen();
    }
    return false;
  }

  Future<void> _newPost() async {
    final photo = await choosePhoto(context, title: 'New post');
    if (photo == null || !mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => NewPostScreen(photo: photo)),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      appBar: AppBar(
        title: const TwoToneTitle('Social', 'Feed'),
        actions: [
          IconButton(
            tooltip: 'New post',
            color: AppColors.green,
            onPressed: _newPost,
            icon: const Icon(Icons.camera_enhance_rounded, size: 28),
          ),
        ],
      ),
      body: _body(),
    );
  }

  Widget _body() {
    if (_error case final error?) return ErrorNotice(error: error, onRetry: _retry);
    final posts = _posts;
    if (posts == null) {
      return Center(child: Lottie.asset('assets/animations/loading.json', width: 240));
    }
    if (posts.isEmpty) {
      return const EmptyNotice(
        image: 'assets/images/empty.png',
        title: 'No posts yet',
        hint: 'Tap the camera to share the first one.',
      );
    }
    return NotificationListener<ScrollNotification>(
      onNotification: _loadMoreNearEnd,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: posts.length,
        itemBuilder: (context, index) => PostCard(key: ValueKey(posts[index].id), posts[index]),
      ),
    );
  }
}
