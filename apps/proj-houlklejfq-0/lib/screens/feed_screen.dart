import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../widgets/avatar.dart';
import '../widgets/empty_state.dart';
import '../widgets/post_card.dart';
import 'profile_screen.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final posts = state.feedPosts;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF7C4DFF), Color(0xFF448AFF)],
                ),
              ),
              child: const Icon(Icons.forum_rounded,
                  size: 19, color: Colors.white),
            ),
            const SizedBox(width: 10),
            const Text('تواصل'),
          ],
        ),
      ),
      body: posts.isEmpty
          ? const EmptyState(
              icon: Icons.home_max_rounded,
              title: 'لا منشورات بعد',
              subtitle: 'ابدأ بمشاركة أول منشور مع المجتمع ✨',
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 110),
              itemCount: posts.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _StoriesRow(
                      users: state.users.values.toList(growable: false));
                }
                return PostCard(post: posts[index - 1]);
              },
            ),
    );
  }
}

class _StoriesRow extends StatelessWidget {
  const _StoriesRow({required this.users});

  final List<User> users;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 112,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount: users.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, index) {
          final user = users[index];
          return SizedBox(
            width: 68,
            child: Column(
              children: [
                UserAvatar(
                  user: user,
                  radius: 29,
                  onTap: () => pushProfile(context, user.id),
                ),
                const SizedBox(height: 6),
                Text(
                  user.name.split(' ').first,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
