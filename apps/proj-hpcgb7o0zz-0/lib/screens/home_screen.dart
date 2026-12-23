import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/counter_entry.dart';
import '../state/counter_store.dart';
import '../widgets/counter_card.dart';
import '../widgets/counter_form_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final CounterStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _titles = ['Day Counter', 'People', 'Events'];

  int _tabIndex = 0;

  CounterStore get _store => widget.store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        final hasEntries = _store.isNotEmpty;
        return Scaffold(
          body: _buildScrollView(context),
          floatingActionButton: hasEntries
              ? FloatingActionButton.extended(
                  key: const Key('new-counter-button'),
                  onPressed: () => _openForm(),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('New counter'),
                  tooltip: 'Add a new counter',
                )
              : null,
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tabIndex,
            onDestinationSelected: (index) {
              if (index == _tabIndex) return;
              HapticFeedback.selectionClick();
              setState(() => _tabIndex = index);
            },
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.event_note_outlined),
                selectedIcon: Icon(Icons.event_note_rounded),
                label: 'Counters',
              ),
              NavigationDestination(
                icon: Icon(Icons.people_outline_rounded),
                selectedIcon: Icon(Icons.people_rounded),
                label: 'People',
              ),
              NavigationDestination(
                icon: Icon(Icons.celebration_outlined),
                selectedIcon: Icon(Icons.celebration_rounded),
                label: 'Events',
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildScrollView(BuildContext context) {
    final entries = _store.entries;
    final children = <Widget>[];

    if (_tabIndex == 0) {
      children.addAll(_cardWidgets(entries));
    } else if (_tabIndex == 1) {
      final groups = _groupEntries(
        entries,
        (entry) => entry.personLabel,
      );
      children.addAll(_groupedWidgets(groups, Icons.person_outline_rounded));
    } else {
      final groups = _groupEntries(entries, (entry) => entry.event);
      children.addAll(
        _groupedWidgets(groups, Icons.celebration_outlined),
      );
    }

    return CustomScrollView(
      key: PageStorageKey<String>('home-tab-$_tabIndex'),
      slivers: [
        SliverAppBar(
          title: Text(_titles[_tabIndex]),
          pinned: true,
        ),
        if (entries.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: _EmptyState(onAdd: () => _openForm()),
          )
        else ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 112)),
        ],
      ],
    );
  }

  List<_EntryGroup> _groupEntries(
    List<CounterEntry> entries,
    String Function(CounterEntry entry) titleOf,
  ) {
    final buckets = <String, List<CounterEntry>>{};
    for (final entry in entries) {
      buckets.putIfAbsent(titleOf(entry), () => []).add(entry);
    }
    final titles = buckets.keys.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return [
      for (final title in titles) _EntryGroup(title: title, entries: buckets[title]!),
    ];
  }

  List<Widget> _groupedWidgets(List<_EntryGroup> groups, IconData icon) {
    final children = <Widget>[];
    for (var i = 0; i < groups.length; i++) {
      final group = groups[i];
      children.add(
        _GroupHeader(
          icon: icon,
          title: group.title,
          count: group.entries.length,
        ),
      );
      children.addAll(
        _cardWidgets(group.entries, showEvent: _tabIndex != 2),
      );
      if (i != groups.length - 1) {
        children.add(const SizedBox(height: 16));
      }
    }
    return children;
  }

  List<Widget> _cardWidgets(
    List<CounterEntry> entries, {
    bool showEvent = true,
  }) {
    return [
      for (final entry in entries)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: CounterCard(
            entry: entry,
            today: _store.today,
            onReset: () => _resetCounter(entry),
            onEdit: () => _openForm(existing: entry),
            onDelete: () => _deleteCounter(entry),
            showEvent: showEvent,
          ),
        ),
    ];
  }

  Future<void> _openForm({CounterEntry? existing}) async {
    final result = await showCounterFormSheet(
      context,
      initial: existing,
      today: _store.today,
    );
    if (result == null || !mounted) return;

    if (existing == null) {
      _store.addEntry(
        event: result.event,
        person: result.person,
        startDate: result.startDate,
      );
      _showMessage('Added "${result.event}".');
    } else {
      _store.updateEntry(
        existing.copyWith(
          event: result.event,
          person: result.person,
          startDate: result.startDate,
        ),
      );
      _showMessage('Updated "${result.event}".');
    }
  }

  void _resetCounter(CounterEntry entry) {
    final previous = _store.resetToZero(entry.id);
    if (previous == null) return;
    HapticFeedback.mediumImpact();
    _showMessage(
      'Reset "${entry.event}" to 0 days.',
      actionLabel: 'Undo',
      onAction: () {
        _store.restoreEntry(previous);
        HapticFeedback.selectionClick();
      },
    );
  }

  void _deleteCounter(CounterEntry entry) {
    final removed = _store.removeEntry(entry.id);
    if (removed == null) return;
    HapticFeedback.mediumImpact();
    _showMessage(
      'Deleted "${entry.event}".',
      actionLabel: 'Undo',
      onAction: () {
        _store.restoreEntry(removed);
        HapticFeedback.selectionClick();
      },
    );
  }

  void _showMessage(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, onPressed: onAction ?? () {}),
        duration: const Duration(seconds: 4),
      ),
    );
  }
}

class _EntryGroup {
  const _EntryGroup({required this.title, required this.entries});

  final String title;
  final List<CounterEntry> entries;
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.icon,
    required this.title,
    required this.count,
  });

  final IconData icon;
  final String title;
  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: colors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: theme.textTheme.labelMedium?.copyWith(
                color: colors.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(32, 16, 32, 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.hourglass_empty_rounded,
                size: 44,
                color: colors.onSecondaryContainer,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'No counters yet',
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Start counting days for any person and any event. You can set a counter to zero at any time.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const Key('empty-add-button'),
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create a counter'),
            ),
          ],
        ),
      ),
    );
  }
}
