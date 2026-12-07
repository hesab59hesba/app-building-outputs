import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../widgets/avatar.dart';
import '../widgets/empty_state.dart';
import '../widgets/post_card.dart';
import 'profile_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    final q = _query.trim().toLowerCase();

    final users = state.users.values
        .where((u) =>
            u.id != state.currentUserId &&
            (q.isEmpty ||
                u.name.toLowerCase().contains(q) ||
                u.handle.toLowerCase().contains(q)))
        .toList(growable: false);
    List<Post> posts = const <Post>[];
    if (q.isNotEmpty) {
      posts = state.posts.values
          .where((p) => p.text.toLowerCase().contains(q))
          .toList();
      posts.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('البحث')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              controller: _controller,
              onChanged: (value) => setState(() => _query = value),
              decoration: InputDecoration(
                hintText: 'ابحث عن أشخاص أو منشورات…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        onPressed: () {
                          _controller.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),
          Expanded(
            child: users.isEmpty && posts.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'لا نتائج',
                    subtitle: 'لم نجد ما يطابق «$_query»، جرّب كلمة أخرى 🔍',
                  )
                : ListView(
                    padding: const EdgeInsets.only(bottom: 110),
                    children: [
                      if (users.isNotEmpty) ...[
                        _sectionHeader('أشخاص', scheme),
                        for (final user in users)
                          ListTile(
                            onTap: () => pushProfile(context, user.id),
                            leading:
                                UserAvatar(user: user, radius: 20, ring: false),
                            title: Text(
                              user.name,
                              style: const TextStyle(
                                  fontSize: 14.5, fontWeight: FontWeight.w800),
                            ),
                            subtitle: Text(
                              '@${user.handle}',
                              style: TextStyle(
                                  fontSize: 12.5,
                                  color: scheme.onSurfaceVariant),
                            ),
                            trailing: FilledButton.tonal(
                              onPressed: () => state.toggleFollow(user.id),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 36),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                textStyle: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700),
                              ),
                              child: Text(
                                state.isFollowing(state.currentUserId, user.id)
                                    ? 'مُتابَع ✓'
                                    : 'متابعة',
                              ),
                            ),
                          ),
                      ],
                      if (posts.isNotEmpty) ...[
                        _sectionHeader('منشورات', scheme),
                        for (final post in posts) PostCard(post: post),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: scheme.onSurface,
        ),
      ),
    );
  }
}
