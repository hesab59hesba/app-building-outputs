import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';
import '../utils.dart';
import '../widgets/avatar.dart';
import '../widgets/empty_state.dart';
import '../screens/profile_screen.dart';

Future<void> showCommentSheet(BuildContext context, Post post) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _CommentSheet(postId: post.id),
  );
}

class _CommentSheet extends StatefulWidget {
  const _CommentSheet({required this.postId});

  final String postId;

  @override
  State<_CommentSheet> createState() => _CommentSheetState();
}

class _CommentSheetState extends State<_CommentSheet> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    AppStateScope.of(context).addComment(widget.postId, text);
    _controller.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final comments = state.comments[widget.postId] ?? const <Comment>[];
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.75,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4, bottom: 10),
              child: Text(
                'التعليقات (${comments.length})',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
            Divider(height: 1, color: scheme.outlineVariant),
            Expanded(
              child: comments.isEmpty
                  ? EmptyState(
                      icon: Icons.chat_bubble_outline,
                      title: 'لا تعليقات بعد',
                      subtitle: 'كن أول من يعلّق على هذا المنشور 💬',
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: comments.length,
                      itemBuilder: (context, index) {
                        final comment = comments[index];
                        final author = state.users[comment.authorId];
                        if (author == null) return const SizedBox.shrink();
                        return ListTile(
                          leading: UserAvatar(
                            user: author,
                            radius: 17,
                            ring: false,
                            onTap: () => pushProfile(context, author.id),
                          ),
                          title: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  author.name,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 13.5, fontWeight: FontWeight.w800),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                timeAgo(comment.createdAt),
                                style: TextStyle(
                                    fontSize: 11, color: scheme.onSurfaceVariant),
                              ),
                            ],
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              comment.text,
                              style: const TextStyle(fontSize: 14, height: 1.4),
                            ),
                          ),
                        );
                      },
                    ),
            ),
            Divider(height: 1, color: scheme.outlineVariant),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(
                        hintText: 'اكتب تعليقًا…',
                      ),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _send,
                    icon: Transform.flip(
                      flipX: true,
                      child: const Icon(Icons.send_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
