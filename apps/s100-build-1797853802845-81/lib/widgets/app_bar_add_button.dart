import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppBarAddButton extends StatelessWidget {
  const AppBarAddButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: () {
        HapticFeedback.mediumImpact();
        onPressed();
      },
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 40),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      icon: const Icon(Icons.add_rounded, size: 20),
      label: const Text('Add'),
    );
  }
}
