import 'package:flutter/material.dart';

import '../app_state.dart';
import 'avatar.dart';

Future<void> showComposerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _ComposerSheet(),
  );
}

class _ComposerSheet extends StatefulWidget {
  const _ComposerSheet();

  @override
  State<_ComposerSheet> createState() => _ComposerSheetState();
}

class _ComposerSheetState extends State<_ComposerSheet> {
  final TextEditingController _controller = TextEditingController();
  static const int maxLength = 280;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (text.isEmpty || text.length > maxLength) return;
    final messenger = ScaffoldMessenger.of(context);
    final state = AppStateScope.of(context);
    state.createPost(text);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('تم نشر المنشور 🎉')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = AppStateScope.of(context).currentUser;
    final length = _controller.text.length;
    final canSubmit = length > 0 && length <= maxLength;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                UserAvatar(user: me, ring: false, radius: 19),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    me.name,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                FilledButton(
                  onPressed: canSubmit ? _submit : null,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 26),
                  ),
                  child: const Text('نشر'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _controller,
              autofocus: true,
              maxLines: 5,
              minLines: 3,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'بماذا تفكّر يا ${me.name.split(' ').first}؟',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
              ),
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 4),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Text(
                '$length/$maxLength',
                style: TextStyle(
                  fontSize: 12,
                  color: length > maxLength
                      ? Theme.of(context).colorScheme.error
                      : Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
