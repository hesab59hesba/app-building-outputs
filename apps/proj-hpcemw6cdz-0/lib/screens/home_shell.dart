import 'package:flutter/material.dart';

import '../core/book_category.dart';
import '../core/motion.dart';
import '../state/library_controller.dart';
import '../widgets/common.dart';
import 'admin_screen.dart';
import 'home_screen.dart';
import 'library_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final LibraryController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  BookCategory? _libraryCategory;

  void _goHome() {
    if (_index == 0) return;
    setState(() => _index = 0);
  }

  void _openLibrary({BookCategory? category}) {
    setState(() {
      _libraryCategory = category;
      _index = 1;
    });
  }

  void _openCategory(BookCategory category) {
    _openLibrary(category: category);
  }

  void _openAdmin() {
    Navigator.of(context).push(
      RiwaqPageRoute<void>(
        builder: (_) => AdminScreen(controller: widget.controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _index,
          children: [
            HomeScreen(
              controller: widget.controller,
              onOpenCategory: _openCategory,
              onOpenLibrary: _openLibrary,
            ),
            LibraryScreen(
              controller: widget.controller,
              selectedCategory: _libraryCategory,
              onCategoryChanged: (category) {
                setState(() => _libraryCategory = category);
              },
            ),
          ],
        ),
      ),
      bottomNavigationBar: RiwaqNavBar(
        selectedIndex: _index,
        onHome: _goHome,
        onLibrary: () => _openLibrary(category: null),
        onAdmin: _openAdmin,
      ),
    );
  }
}
