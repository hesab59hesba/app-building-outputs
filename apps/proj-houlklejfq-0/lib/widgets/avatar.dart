import 'package:flutter/material.dart';

import '../models.dart';

const List<List<Color>> kAvatarGradients = [
  [Color(0xFF7C4DFF), Color(0xFF448AFF)],
  [Color(0xFFFF7043), Color(0xFFFFCA28)],
  [Color(0xFFEC407A), Color(0xFF8E24AA)],
  [Color(0xFF00BFA5), Color(0xFF00B0FF)],
  [Color(0xFFF06292), Color(0xFFFF8A65)],
  [Color(0xFF5C6BC0), Color(0xFF7E57C2)],
];

const List<String> kAvatarChoices = [
  '🌟', '🧑‍💻', '🌸', '🦉', '🕊️', '🏃', '🌼', '🧭', '🎨', '🚀', '🌙', '🍀',
];

List<Color> avatarGradient(String id) {
  var sum = 0;
  for (final c in id.codeUnits) {
    sum += c;
  }
  return kAvatarGradients[sum % kAvatarGradients.length];
}

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.user,
    this.radius = 22,
    this.ring = true,
    this.onTap,
  });

  final User user;
  final double radius;
  final bool ring;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = avatarGradient(user.id);
    final core = CircleAvatar(
      radius: radius,
      backgroundColor: colors.first.withValues(alpha: 0.15),
      child: Text(
        user.avatar,
        style: TextStyle(fontSize: radius * 0.85, height: 1.1),
      ),
    );
    Widget avatar = ring
        ? Container(
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: colors,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).scaffoldBackgroundColor,
              ),
              child: core,
            ),
          )
        : core;

    if (onTap != null) {
      avatar = GestureDetector(onTap: onTap, child: avatar);
    }
    return avatar;
  }
}
