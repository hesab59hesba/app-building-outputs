import 'package:flutter/material.dart';

import '../widgets/ink_tab_bar.dart';
import '../widgets/paper_backdrop.dart';
import '../widgets/compose_sheet.dart';
import 'discover_screen.dart';
import 'profile_screen.dart';
import 'saved_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const DiscoverScreen(),
      SavedScreen(onExplore: () => _select(0)),
      const ProfileScreen(),
    ];
  }

  void _select(int index) {
    if (_index == index) {
      return;
    }
    setState(() => _index = index);
  }

  Future<void> _openCompose() async {
    final published = await showComposeSheet(context);
    if (!mounted || published != true) {
      return;
    }
    setState(() => _index = 0);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            'تم نشر الكود. أصبح جاهزًا للنسخ والحفظ.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onInverseSurface,
                ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBody: true,
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(child: PaperBackdrop()),
          ),
          IndexedStack(
            index: _index,
            children: _screens,
          ),
        ],
      ),
      bottomNavigationBar: InkTabBar(
        currentIndex: _index,
        onChanged: _select,
        onCompose: _openCompose,
      ),
    );
  }
}
