import 'package:flutter/material.dart';

import '../app_state.dart';
import 'avatar.dart';

Future<void> showEditProfileSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _EditProfileSheet(),
  );
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet();

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _name;
  late final TextEditingController _bio;
  late String _avatar;

  @override
  void initState() {
    super.initState();
    final me = AppStateScope.of(context).currentUser;
    _name = TextEditingController(text: me.name);
    _bio = TextEditingController(text: me.bio);
    _avatar = me.avatar;
  }

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  void _save() {
    final messenger = ScaffoldMessenger.of(context);
    final state = AppStateScope.of(context);
    state.updateProfile(name: _name.text, bio: _bio.text, avatar: _avatar);
    Navigator.of(context).pop();
    messenger.showSnackBar(
      const SnackBar(content: Text('تم تحديث ملفك الشخصي ✅')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                'تعديل الملف الشخصي',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(height: 18),
            const Text('الصورة الرمزية',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final emoji in kAvatarChoices)
                  GestureDetector(
                    onTap: () => setState(() => _avatar = emoji),
                    child: Container(
                      padding: const EdgeInsets.all(2.5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _avatar == emoji
                              ? scheme.primary
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 21,
                        backgroundColor:
                            scheme.primary.withValues(alpha: 0.10),
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 19),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'الاسم',
                hintText: 'اكتب اسمك الظاهر',
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _bio,
              decoration: const InputDecoration(
                labelText: 'النبذة',
                hintText: 'عرّف الناس بنفسك',
              ),
              maxLines: 2,
              maxLength: 90,
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                child: const Text('حفظ التغييرات'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
