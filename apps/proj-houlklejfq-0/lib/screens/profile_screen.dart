import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets/avatar.dart';
import '../widgets/edit_profile_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/post_card.dart';

void pushProfile(BuildContext context, String userId) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => ProfileScreen(userId: userId)),
  );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, this.userId});

  /// Null means "the current user".
  final String? userId;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final id = userId ?? state.currentUserId;
    final user = state.users[id];

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('المستخدم غير موجود')),
      );
    }

    final scheme = Theme.of(context).colorScheme;
    final isMe = id == state.currentUserId;
    final isFollowing = state.isFollowing(state.currentUserId, id);
    final posts = state.postsBy(id);

    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 110),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  scheme.primary.withValues(alpha: 0.16),
                  scheme.secondary.withValues(alpha: 0.10),
                ],
              ),
            ),
            child: Column(
              children: [
                UserAvatar(user: user, radius: 40),
                const SizedBox(height: 12),
                Text(
                  user.name,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 3),
                Text(
                  '@${user.handle}',
                  style: TextStyle(
                      fontSize: 13.5, color: scheme.onSurfaceVariant),
                ),
                if (user.bio.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    user.bio,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 14, height: 1.5, color: scheme.onSurface),
                  ),
                ],
              ],
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  _Stat(value: '${posts.length}', label: 'منشور'),
                  _divider(scheme),
                  _Stat(
                      value: '${state.followerCount(id)}', label: 'متابِع'),
                  _divider(scheme),
                  _Stat(
                      value: '${state.followingCount(id)}', label: 'يتابع'),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: isMe
                ? FilledButton.tonal(
                    onPressed: () => showEditProfileSheet(context),
                    child: const Text('تعديل الملف الشخصي'),
                  )
                : FilledButton(
                    onPressed: () => state.toggleFollow(id),
                    style: FilledButton.styleFrom(
                      backgroundColor:
                          isFollowing ? scheme.secondaryContainer : null,
                      foregroundColor:
                          isFollowing ? scheme.onSecondaryContainer : null,
                    ),
                    child: Text(isFollowing ? 'مُتابَع ✓' : 'متابعة'),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
            child: Text(
              'المنشورات',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: scheme.onSurface,
              ),
            ),
          ),
          if (posts.isEmpty)
            const EmptyState(
              icon: Icons.edit_note_rounded,
              title: 'لا منشورات بعد',
              subtitle: 'ستظهر منشورات هذا الحساب هنا 🌱',
            )
          else
            for (final post in posts) PostCard(post: post),
        ],
      ),
    );
  }

  Widget _divider(ColorScheme scheme) => Container(
        width: 1,
        height: 30,
        color: scheme.outlineVariant,
      );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
