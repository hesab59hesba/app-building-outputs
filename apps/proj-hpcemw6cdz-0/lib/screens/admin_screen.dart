import 'package:flutter/material.dart';

import '../core/app_strings.dart';
import '../core/app_theme.dart';
import '../core/motion.dart';
import '../data/library_repository.dart';
import '../models/novel.dart';
import '../state/library_controller.dart';
import '../widgets/arch_mark.dart';
import '../widgets/book_cover.dart';
import '../widgets/common.dart';
import 'novel_form_screen.dart';

enum _AdminFilter { all, published, drafts }

enum _NovelMenuAction { edit, togglePublish, delete }

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key, required this.controller});

  final LibraryController controller;

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final FocusNode _passwordFocus = FocusNode();
  final Set<int> _busyIds = {};

  bool _obscurePassword = true;
  bool _unlocking = false;
  String? _loginError;
  _AdminFilter _filter = _AdminFilter.all;

  @override
  void dispose() {
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _unlock() async {
    if (_unlocking) return;
    final strings = AppStrings.of(context);
    final password = _passwordController.text;
    if (password.isEmpty) {
      setState(() => _loginError = strings.adminPasswordRequired);
      _passwordFocus.requestFocus();
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _unlocking = true;
      _loginError = null;
    });
    try {
      final unlocked = await widget.controller.unlockAdmin(password);
      if (!mounted) return;
      if (unlocked) {
        _passwordController.clear();
        setState(() {
          _obscurePassword = true;
          _filter = _AdminFilter.all;
        });
      } else {
        setState(() => _loginError = strings.adminWrongPassword);
        _passwordFocus.requestFocus();
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loginError = strings.adminLoginFailed);
      }
    } finally {
      if (mounted) {
        setState(() => _unlocking = false);
      }
    }
  }

  void _lock() {
    FocusScope.of(context).unfocus();
    setState(() {
      _filter = _AdminFilter.all;
      _loginError = null;
    });
    widget.controller.lockAdmin();
    showRiwaqSnack(context, message: AppStrings.of(context).lockedToast);
  }

  Future<void> _openForm([Novel? novel]) async {
    final saved = await Navigator.of(context).push<bool>(
      RiwaqPageRoute<bool>(
        builder: (_) => NovelFormScreen(
          controller: widget.controller,
          existing: novel,
        ),
      ),
    );
    if (saved == true && mounted) {
      showRiwaqSnack(context, message: AppStrings.of(context).novelSavedToast);
    }
  }

  Future<void> _openSecurity() async {
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      constraints: const BoxConstraints(maxWidth: 560),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => _SecuritySheet(controller: widget.controller),
    );
    if (changed == true && mounted) {
      showRiwaqSnack(
        context,
        message: AppStrings.of(context).passwordChangedToast,
      );
    }
  }

  Future<void> _togglePublished(Novel novel) async {
    if (_busyIds.contains(novel.id)) return;
    final next = !novel.published;
    setState(() => _busyIds.add(novel.id));
    try {
      await widget.controller.setPublished(novel, next);
      if (!mounted) return;
      final strings = AppStrings.of(context);
      showRiwaqSnack(
        context,
        message: next ? strings.publishedToast : strings.draftToast,
      );
    } catch (error) {
      if (mounted) {
        final strings = AppStrings.of(context);
        showRiwaqSnack(
          context,
          message: strings.describeLibraryError(error),
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busyIds.remove(novel.id));
      }
    }
  }

  Future<void> _deleteNovel(Novel novel) async {
    if (_busyIds.contains(novel.id)) return;
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(Icons.delete_outline_rounded,
              color: theme.colorScheme.error),
          title: Text(strings.deleteTitle),
          content: Text(strings.deleteBody(novel.title)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(strings.cancel),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: theme.colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(strings.delete),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busyIds.add(novel.id));
    try {
      await widget.controller.deleteNovel(novel);
      if (!mounted) return;
      showRiwaqSnack(context, message: AppStrings.of(context).deletedToast);
    } catch (error) {
      if (mounted) {
        final current = AppStrings.of(context);
        showRiwaqSnack(
          context,
          message: current.describeLibraryError(error),
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busyIds.remove(novel.id));
      }
    }
  }

  void _handleMenu(Novel novel, _NovelMenuAction action) {
    switch (action) {
      case _NovelMenuAction.edit:
        _openForm(novel);
        break;
      case _NovelMenuAction.togglePublish:
        _togglePublished(novel);
        break;
      case _NovelMenuAction.delete:
        _deleteNovel(novel);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final unlocked = widget.controller.adminUnlocked;
        return Scaffold(
          appBar: AppBar(
            title: Text(s.adminTitle),
            actions: unlocked
                ? [
                    IconButton(
                      tooltip: s.adminMenuSecurity,
                      onPressed: _openSecurity,
                      icon: const Icon(Icons.shield_outlined),
                    ),
                    IconButton(
                      tooltip: s.adminMenuLock,
                      onPressed: _lock,
                      icon: const Icon(Icons.lock_outline_rounded),
                    ),
                    const SizedBox(width: 4),
                  ]
                : null,
          ),
          body: unlocked ? _buildPanel(context, s) : _buildLocked(context, s),
        );
      },
    );
  }

  Widget _buildLocked(BuildContext context, AppStrings s) {
    final theme = Theme.of(context);
    final palette = RiwaqPalette.of(context);
    return SafeArea(
      top: false,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 36),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      gradient: palette.inkGradient,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: palette.goldBright.withValues(alpha: 0.4),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: palette.inkDeep.withValues(alpha: 0.24),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Center(
                      child: ArchMark(
                        size: 44,
                        color: palette.goldBright,
                        accent: palette.onInk,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  s.adminLoginTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  s.adminLoginBody,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 24),
                _AdminPasswordField(
                  controller: _passwordController,
                  focusNode: _passwordFocus,
                  label: s.adminPasswordLabel,
                  hint: s.adminPasswordHint,
                  obscure: _obscurePassword,
                  enabled: !_unlocking,
                  showLabel: s.showPassword,
                  hideLabel: s.hidePassword,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _unlock(),
                  onToggle: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                ),
                if (_loginError != null) ...[
                  const SizedBox(height: 12),
                  _InlineError(message: _loginError!),
                ],
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: _unlocking ? null : _unlock,
                  child: _unlocking
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: theme.colorScheme.onPrimary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(s.adminUnlocking),
                          ],
                        )
                      : Text(s.adminUnlock),
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: palette.goldTint,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: palette.gold.withValues(alpha: 0.28),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline_rounded,
                          size: 20, color: palette.gold),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          s.adminDefaultPasswordHint,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface,
                            height: 1.55,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 18,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        s.adminOwnerNote,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPanel(BuildContext context, AppStrings s) {
    final controller = widget.controller;
    final all = List<Novel>.of(controller.allNovels)
      ..sort((a, b) {
        final updated = b.updatedAt.compareTo(a.updatedAt);
        return updated != 0 ? updated : b.id.compareTo(a.id);
      });
    final filtered = switch (_filter) {
      _AdminFilter.all => all,
      _AdminFilter.published => all.where((novel) => novel.published).toList(),
      _AdminFilter.drafts => all.where((novel) => !novel.published).toList(),
    };
    return SafeArea(
      top: false,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final horizontal = width < 500 ? 18.0 : (width < 900 ? 28.0 : 40.0);
          return RefreshIndicator(
            onRefresh: controller.refreshNovels,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontal,
                        10,
                        horizontal,
                        40,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.adminPanelSubtitle,
                            style:
                                Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                      height: 1.5,
                                    ),
                          ),
                          const SizedBox(height: 18),
                          _buildStats(context, s, all),
                          const SizedBox(height: 26),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 980),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildShelfHeader(
                                    context, s, filtered.length, width),
                                const SizedBox(height: 14),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    _AdminFilterChip(
                                      label: s.filterAll,
                                      selected: _filter == _AdminFilter.all,
                                      onTap: () => setState(
                                          () => _filter = _AdminFilter.all),
                                    ),
                                    _AdminFilterChip(
                                      label: s.filterPublished,
                                      selected:
                                          _filter == _AdminFilter.published,
                                      onTap: () => setState(() =>
                                          _filter = _AdminFilter.published),
                                    ),
                                    _AdminFilterChip(
                                      label: s.filterDrafts,
                                      selected: _filter == _AdminFilter.drafts,
                                      onTap: () => setState(
                                          () => _filter = _AdminFilter.drafts),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                if (all.isEmpty)
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .surfaceContainerLow,
                                      borderRadius:
                                          BorderRadius.circular(RiwaqRadius.xl),
                                      border: Border.all(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .outlineVariant,
                                      ),
                                    ),
                                    child: EmptyStateView(
                                      compact: true,
                                      title: s.adminEmptyTitle,
                                      body: s.adminEmptyBody,
                                      actionLabel: s.addNovel,
                                      actionIcon: Icons.add_rounded,
                                      onAction: () => _openForm(),
                                    ),
                                  )
                                else if (filtered.isEmpty)
                                  _FilterEmptyPanel(
                                    message: s.adminFilterEmpty,
                                    actionLabel: s.filterAll,
                                    onAction: () {
                                      setState(
                                          () => _filter = _AdminFilter.all);
                                    },
                                  )
                                else
                                  _buildList(context, s, filtered),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStats(BuildContext context, AppStrings s, List<Novel> all) {
    final controller = widget.controller;
    final stats = <(IconData, String, String, bool)>[
      (
        Icons.auto_stories_outlined,
        s.statTotal,
        s.compactNumber(all.length),
        false
      ),
      (
        Icons.public_rounded,
        s.statPublished,
        s.compactNumber(controller.publishedCount),
        false
      ),
      (
        Icons.edit_note_rounded,
        s.statDrafts,
        s.compactNumber(controller.draftCount),
        false
      ),
      (
        Icons.visibility_outlined,
        s.statReads,
        s.compactNumber(controller.totalReads),
        false
      ),
      (
        Icons.download_outlined,
        s.statDownloads,
        s.compactNumber(controller.totalDownloads),
        true
      ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width < 430
            ? 2
            : width < 760
                ? 3
                : width < 1020
                    ? 4
                    : 5;
        const gap = 12.0;
        final cardWidth = (width - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (icon, label, value, highlight) in stats)
              SizedBox(
                width: cardWidth,
                child: _StatCard(
                  icon: icon,
                  label: label,
                  value: value,
                  highlight: highlight,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildShelfHeader(
    BuildContext context,
    AppStrings s,
    int filteredCount,
    double availableWidth,
  ) {
    final theme = Theme.of(context);
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          s.adminShelfTitle,
          style:
              theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          s.resultCount(filteredCount),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
    final addButton = FilledButton.icon(
      onPressed: () => _openForm(),
      icon: const Icon(Icons.add_rounded),
      label: Text(s.addNovel),
    );
    if (availableWidth < 600) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          titleBlock,
          const SizedBox(height: 12),
          addButton,
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: titleBlock),
        const SizedBox(width: 12),
        addButton,
      ],
    );
  }

  Widget _buildList(BuildContext context, AppStrings s, List<Novel> novels) {
    final theme = Theme.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(RiwaqRadius.lg),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          for (var i = 0; i < novels.length; i++) ...[
            if (i > 0)
              Divider(height: 1, color: theme.colorScheme.outlineVariant),
            _AdminNovelRow(
              novel: novels[i],
              coverPath: widget.controller.coverPathFor(novels[i]),
              busy: _busyIds.contains(novels[i].id),
              onTap: () => _openForm(novels[i]),
              onAction: (action) => _handleMenu(novels[i], action),
            ),
          ],
        ],
      ),
    );
  }
}

class _AdminPasswordField extends StatelessWidget {
  const _AdminPasswordField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.obscure,
    required this.enabled,
    required this.showLabel,
    required this.hideLabel,
    required this.onToggle,
    this.focusNode,
    this.textInputAction,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String label;
  final String hint;
  final bool obscure;
  final bool enabled;
  final String showLabel;
  final String hideLabel;
  final VoidCallback onToggle;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscure,
      enabled: enabled,
      autocorrect: false,
      enableSuggestions: false,
      textInputAction: textInputAction,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: const Icon(Icons.lock_outline_rounded),
        suffixIcon: IconButton(
          tooltip: obscure ? showLabel : hideLabel,
          onPressed: enabled ? onToggle : null,
          icon: Icon(
            obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
        ),
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: theme.colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onErrorContainer,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.highlight,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = RiwaqPalette.of(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 76),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: highlight
              ? palette.gold.withValues(alpha: 0.45)
              : theme.colorScheme.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: palette.goldTint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 20, color: palette.gold),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminFilterChip extends StatelessWidget {
  const _AdminFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return PressableScale(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      semanticLabel: label,
      child: AnimatedContainer(
        duration: RiwaqMotion.quick,
        curve: RiwaqMotion.enter,
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: selected ? scheme.onPrimary : scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterEmptyPanel extends StatelessWidget {
  const _FilterEmptyPanel({
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(RiwaqRadius.lg),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(
            Icons.filter_alt_off_rounded,
            size: 30,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}

class _AdminNovelRow extends StatelessWidget {
  const _AdminNovelRow({
    required this.novel,
    required this.coverPath,
    required this.busy,
    required this.onTap,
    required this.onAction,
  });

  final Novel novel;
  final String? coverPath;
  final bool busy;
  final VoidCallback onTap;
  final ValueChanged<_NovelMenuAction> onAction;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final palette = RiwaqPalette.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: busy ? null : onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 14, 4, 14),
          child: Row(
            children: [
              SizedBox(
                width: 54,
                height: 81,
                child: BookCover(
                  title: novel.title,
                  author: novel.author,
                  category: novel.category,
                  coverPath: coverPath,
                  borderRadius: 8,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      novel.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      novel.author,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Wrap(
                      spacing: 8,
                      runSpacing: 5,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _StatusPill(published: novel.published),
                        _MetaBit(
                          icon: novel.pages != null
                              ? Icons.menu_book_outlined
                              : Icons.sell_outlined,
                          text: novel.pages != null
                              ? s.pageCount(novel.pages!)
                              : s.categoryLabel(novel.category),
                        ),
                        _MetaBit(
                          icon: Icons.visibility_outlined,
                          text: s.compactNumber(novel.readCount),
                        ),
                        _MetaBit(
                          icon: Icons.download_outlined,
                          text: s.compactNumber(novel.downloadCount),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 2),
              if (busy)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: palette.gold,
                    ),
                  ),
                )
              else
                PopupMenuButton<_NovelMenuAction>(
                  tooltip: s.moreActions,
                  icon: const Icon(Icons.more_horiz_rounded),
                  color: theme.colorScheme.surfaceContainerHigh,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  position: PopupMenuPosition.under,
                  onSelected: onAction,
                  itemBuilder: (context) => [
                    PopupMenuItem<_NovelMenuAction>(
                      value: _NovelMenuAction.edit,
                      child: _MenuRow(
                        icon: Icons.edit_outlined,
                        label: s.menuEdit,
                      ),
                    ),
                    PopupMenuItem<_NovelMenuAction>(
                      value: _NovelMenuAction.togglePublish,
                      child: _MenuRow(
                        icon: novel.published
                            ? Icons.visibility_off_outlined
                            : Icons.publish_rounded,
                        label:
                            novel.published ? s.menuUnpublish : s.menuPublish,
                      ),
                    ),
                    PopupMenuItem<_NovelMenuAction>(
                      value: _NovelMenuAction.delete,
                      child: _MenuRow(
                        icon: Icons.delete_outline_rounded,
                        label: s.menuDelete,
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.published});

  final bool published;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final palette = RiwaqPalette.of(context);
    final color = published ? palette.gold : theme.colorScheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        published ? s.statusPublished : s.statusDraft,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MetaBit extends StatelessWidget {
  const _MetaBit({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(text, style: theme.textTheme.labelSmall?.copyWith(color: color)),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effective = color ?? theme.colorScheme.onSurface;
    return Row(
      children: [
        Icon(icon, size: 20, color: effective),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(color: effective),
          ),
        ),
      ],
    );
  }
}

class _SecuritySheet extends StatefulWidget {
  const _SecuritySheet({required this.controller});

  final LibraryController controller;

  @override
  State<_SecuritySheet> createState() => _SecuritySheetState();
}

class _SecuritySheetState extends State<_SecuritySheet> {
  final TextEditingController _currentController = TextEditingController();
  final TextEditingController _newController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    final strings = AppStrings.of(context);
    final current = _currentController.text;
    final next = _newController.text;
    final confirm = _confirmController.text;
    if (current.isEmpty) {
      setState(() => _error = strings.adminPasswordRequired);
      return;
    }
    if (next.length < minAdminPasswordLength) {
      setState(() => _error = strings.passwordTooShort);
      return;
    }
    if (next != confirm) {
      setState(() => _error = strings.passwordsDoNotMatch);
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final changed =
          await widget.controller.changeAdminPassword(current, next);
      if (!mounted) return;
      if (!changed) {
        setState(() {
          _saving = false;
          _error = strings.currentPasswordWrong;
        });
        return;
      }
      Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = strings.describeLibraryError(error);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final palette = RiwaqPalette.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 28),
        child: Align(
          alignment: AlignmentDirectional.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: palette.goldTint,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.shield_outlined, color: palette.gold),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        s.securityTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  s.securityBody,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 20),
                _AdminPasswordField(
                  controller: _currentController,
                  label: s.currentPassword,
                  hint: s.adminPasswordHint,
                  obscure: _obscureCurrent,
                  enabled: !_saving,
                  showLabel: s.showPassword,
                  hideLabel: s.hidePassword,
                  textInputAction: TextInputAction.next,
                  onToggle: () {
                    setState(() => _obscureCurrent = !_obscureCurrent);
                  },
                ),
                const SizedBox(height: 12),
                _AdminPasswordField(
                  controller: _newController,
                  label: s.newPassword,
                  hint: s.newPasswordHint,
                  obscure: _obscureNew,
                  enabled: !_saving,
                  showLabel: s.showPassword,
                  hideLabel: s.hidePassword,
                  textInputAction: TextInputAction.next,
                  onToggle: () {
                    setState(() => _obscureNew = !_obscureNew);
                  },
                ),
                const SizedBox(height: 12),
                _AdminPasswordField(
                  controller: _confirmController,
                  label: s.confirmPassword,
                  hint: s.confirmPasswordHint,
                  obscure: _obscureConfirm,
                  enabled: !_saving,
                  showLabel: s.showPassword,
                  hideLabel: s.hidePassword,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  onToggle: () {
                    setState(() => _obscureConfirm = !_obscureConfirm);
                  },
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  _InlineError(message: _error!),
                ],
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: _saving
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: theme.colorScheme.onPrimary,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(s.savingPassword),
                          ],
                        )
                      : Text(s.savePassword),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
