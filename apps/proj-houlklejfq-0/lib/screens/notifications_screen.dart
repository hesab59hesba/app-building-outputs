import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../utils.dart';
import '../widgets/avatar.dart';
import '../widgets/empty_state.dart';
import 'profile_screen.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final items = state.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإشعارات'),
        actions: [
          IconButton(
            onPressed: state.unreadCount > 0
                ? state.markAllNotificationsRead
                : null,
            icon: const Icon(Icons.done_all_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_none_rounded,
              title: 'لا إشعارات بعد',
              subtitle: 'ستظهر الإعجابات والتعليقات والمتابعات هنا 🔔',
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 110),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 2),
              itemBuilder: (context, index) {
                final n = items[index];
                final actor = state.users[n.actorId];
                if (actor == null) return const SizedBox.shrink();
                return _NotificationTile(
                  notification: n,
                  actor: actor,
                  onTap: () => pushProfile(context, actor.id),
                );
              },
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.actor,
    required this.onTap,
  });

  final AppNotification notification;
  final User actor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (icon, iconColor, action) = switch (notification.type) {
      NotificationType.like => (
          Icons.favorite_rounded,
          const Color(0xFFE5397A),
          'أعجب بمنشورك'
        ),
      NotificationType.comment => (
          Icons.chat_bubble_rounded,
          const Color(0xFF3D7BFF),
          'علّق على منشورك'
        ),
      NotificationType.follow => (
          Icons.person_add_rounded,
          const Color(0xFF2BB673),
          'بدأ بمتابعتك'
        ),
    };

    return Material(
      color: notification.read
          ? Colors.transparent
          : scheme.primary.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(16),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onTap: onTap,
        leading: Stack(
          clipBehavior: Clip.none,
          children: [
            UserAvatar(user: actor, radius: 20, ring: false),
            PositionedDirectional(
              end: -3,
              bottom: -3,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.surface,
                  border: Border.all(color: scheme.outlineVariant, width: 1),
                ),
                child: Icon(icon, size: 12, color: iconColor),
              ),
            ),
          ],
        ),
        title: Text(
          '${actor.name} $action',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          timeAgo(notification.createdAt),
          style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
        ),
        trailing: notification.read
            ? null
            : Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary,
                ),
              ),
      ),
    );
  }
}
