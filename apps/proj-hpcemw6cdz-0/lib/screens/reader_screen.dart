import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdfrx/pdfrx.dart';

import '../core/app_strings.dart';
import '../core/app_theme.dart';
import '../core/motion.dart';
import '../models/novel.dart';

class ReaderScreen extends StatefulWidget {
  const ReaderScreen({
    super.key,
    required this.novel,
    required this.pdfPath,
  });

  final Novel novel;
  final String pdfPath;

  @override
  State<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends State<ReaderScreen> {
  static const Color _readerBackground = Color(0xFF050B14);

  final PdfViewerController _controller = PdfViewerController();
  int? _totalPages;
  int _currentPage = 1;
  bool _ready = false;
  bool _missing = false;
  bool _showChrome = true;
  double? _dragPage;
  int _reloadToken = 0;

  bool get _reduceMotion =>
      MediaQuery.maybeOf(context)?.disableAnimations ?? false;

  @override
  void initState() {
    super.initState();
    _missing = !File(widget.pdfPath).existsSync();
  }

  void _reload() {
    setState(() {
      _missing = !File(widget.pdfPath).existsSync();
      _ready = false;
      _totalPages = null;
      _currentPage = 1;
      _dragPage = null;
      _showChrome = true;
      _reloadToken++;
    });
  }

  Future<void> _jumpToPage(int page) async {
    if (!_ready || _totalPages == null || !_controller.isReady) return;
    final target = page.clamp(1, _totalPages!);
    setState(() => _dragPage = null);
    HapticFeedback.selectionClick();
    try {
      await _controller.goToPage(
        pageNumber: target,
        duration: _reduceMotion ? Duration.zero : RiwaqMotion.fast,
      );
    } catch (_) {
      // Keep the current page if the viewer rejects the jump.
    }
  }

  Future<void> _zoom(bool zoomIn) async {
    if (!_ready || !_controller.isReady) return;
    HapticFeedback.selectionClick();
    try {
      final duration = _reduceMotion ? Duration.zero : RiwaqMotion.fast;
      if (zoomIn) {
        await _controller.zoomUp(loop: false, duration: duration);
      } else {
        await _controller.zoomDown(loop: false, duration: duration);
      }
    } catch (_) {
      // Zoom limits are harmless; ignore rejected zoom steps.
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = RiwaqPalette.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: palette.inkDeep,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: _readerBackground,
        body: Stack(
          children: [
            Positioned.fill(
              child: _missing ? _buildMissing(context) : _buildViewer(context),
            ),
            _buildTopBar(context),
            if (!_missing) _buildBottomBar(context),
          ],
        ),
      ),
    );
  }

  Widget _buildViewer(BuildContext context) {
    final s = AppStrings.of(context);
    final palette = RiwaqPalette.dark;
    return PdfViewer.file(
      widget.pdfPath,
      key: ValueKey<int>(_reloadToken),
      controller: _controller,
      params: PdfViewerParams(
        backgroundColor: _readerBackground,
        pageAnchor: PdfPageAnchor.top,
        pageDropShadow: BoxShadow(
          color: Colors.black.withValues(alpha: 0.5),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
        onViewerReady: (document, controller) {
          if (!mounted) return;
          setState(() {
            _totalPages = document.pages.length;
            _currentPage = controller.pageNumber ?? 1;
            _ready = true;
          });
        },
        onPageChanged: (pageNumber) {
          if (!mounted || pageNumber == null) return;
          setState(() => _currentPage = pageNumber);
        },
        onGeneralTap: (context, controller, details) {
          if (details.type != PdfViewerGeneralTapType.tap) return false;
          setState(() => _showChrome = !_showChrome);
          return true;
        },
        loadingBannerBuilder: (context, bytesDownloaded, totalBytes) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.6,
                      color: palette.goldBright,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    s.readerLoading,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: palette.onInkMuted,
                        ),
                  ),
                ],
              ),
            ),
          );
        },
        errorBannerBuilder: (context, error, stackTrace, documentRef) {
          return _ReaderMessage(
            icon: Icons.menu_book_rounded,
            title: s.readerErrorTitle,
            body: s.readerErrorBody,
            retryLabel: s.readerRetry,
            backLabel: s.backTooltip,
            onRetry: _reload,
            onBack: () => Navigator.of(context).maybePop(),
          );
        },
      ),
    );
  }

  Widget _buildMissing(BuildContext context) {
    final s = AppStrings.of(context);
    return _ReaderMessage(
      icon: Icons.file_present_rounded,
      title: s.readerMissingTitle,
      body: s.readerMissingBody,
      retryLabel: s.readerRetry,
      backLabel: s.backTooltip,
      onRetry: _reload,
      onBack: () => Navigator.of(context).maybePop(),
    );
  }

  Widget _buildTopBar(BuildContext context) {
    final s = AppStrings.of(context);
    final palette = RiwaqPalette.dark;
    final visible = _showChrome || _missing;
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedOpacity(
          opacity: visible ? 1 : 0,
          duration: _reduceMotion ? Duration.zero : RiwaqMotion.fast,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  _readerBackground.withValues(alpha: 0.94),
                  _readerBackground.withValues(alpha: 0.6),
                  _readerBackground.withValues(alpha: 0.0),
                ],
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 16, 28),
                child: Row(
                  children: [
                    Material(
                      color: palette.ink.withValues(alpha: 0.72),
                      shape: const CircleBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: BackButton(
                        color: palette.onInk,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Tooltip(
                        message: s.backTooltip,
                        excludeFromSemantics: true,
                        child: Text(
                          widget.novel.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: palette.onInk,
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    final s = AppStrings.of(context);
    final palette = RiwaqPalette.dark;
    final total = _totalPages;
    final canNavigate = _ready && total != null && _controller.isReady;
    final maxPage = (total ?? 1).toDouble();
    final current = (_dragPage ?? _currentPage.toDouble()).clamp(1.0, maxPage);
    final hasMultiplePages = total != null && total > 1;
    final divisions =
        total != null && total > 1 && total <= 600 ? total - 1 : null;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: IgnorePointer(
        ignoring: !_showChrome,
        child: AnimatedOpacity(
          opacity: _showChrome ? 1 : 0,
          duration: _reduceMotion ? Duration.zero : RiwaqMotion.fast,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(RiwaqRadius.xl),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: palette.ink.withValues(alpha: 0.78),
                  border: Border(
                    top: BorderSide(
                      color: palette.goldBright.withValues(alpha: 0.22),
                    ),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                    child: Center(
                      heightFactor: 1,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                _ReaderIconButton(
                                  tooltip: s.readerZoomOut,
                                  icon: Icons.zoom_out_rounded,
                                  onPressed:
                                      canNavigate ? () => _zoom(false) : null,
                                ),
                                Expanded(
                                  child: Center(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: palette.onInk
                                            .withValues(alpha: 0.08),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Text(
                                        canNavigate
                                            ? s.readerPageOf(
                                                current.round(), total)
                                            : s.readerLoading,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .labelLarge
                                            ?.copyWith(color: palette.onInk),
                                      ),
                                    ),
                                  ),
                                ),
                                _ReaderIconButton(
                                  tooltip: s.readerZoomIn,
                                  icon: Icons.zoom_in_rounded,
                                  onPressed:
                                      canNavigate ? () => _zoom(true) : null,
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Row(
                                children: [
                                  _ReaderIconButton(
                                    tooltip: s.readerPrevious,
                                    icon: Icons.chevron_left_rounded,
                                    onPressed: canNavigate && _currentPage > 1
                                        ? () => _jumpToPage(_currentPage - 1)
                                        : null,
                                  ),
                                  Expanded(
                                    child: Semantics(
                                      label: s.readerPageLabel,
                                      child: Slider(
                                        value: current,
                                        min: 1,
                                        max: maxPage,
                                        divisions: divisions,
                                        onChanged:
                                            canNavigate && hasMultiplePages
                                                ? (value) => setState(
                                                    () => _dragPage = value)
                                                : null,
                                        onChangeEnd:
                                            canNavigate && hasMultiplePages
                                                ? (value) =>
                                                    _jumpToPage(value.round())
                                                : null,
                                      ),
                                    ),
                                  ),
                                  _ReaderIconButton(
                                    tooltip: s.readerNext,
                                    icon: Icons.chevron_right_rounded,
                                    onPressed: canNavigate &&
                                            _currentPage < total
                                        ? () => _jumpToPage(_currentPage + 1)
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReaderIconButton extends StatelessWidget {
  const _ReaderIconButton({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = RiwaqPalette.dark;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
      color: palette.onInk,
      disabledColor: palette.onInkMuted.withValues(alpha: 0.35),
      style: IconButton.styleFrom(
        backgroundColor: palette.onInk.withValues(alpha: 0.08),
        minimumSize: const Size(48, 48),
      ),
    );
  }
}

class _ReaderMessage extends StatelessWidget {
  const _ReaderMessage({
    required this.icon,
    required this.title,
    required this.body,
    required this.retryLabel,
    required this.backLabel,
    required this.onRetry,
    required this.onBack,
  });

  final IconData icon;
  final String title;
  final String body;
  final String retryLabel;
  final String backLabel;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final palette = RiwaqPalette.dark;
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 96, 24, 48),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  color: palette.ink,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: palette.goldBright.withValues(alpha: 0.35),
                  ),
                ),
                child: Icon(icon, size: 42, color: palette.goldBright),
              ),
              const SizedBox(height: 22),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: palette.onInk,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                body,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: palette.onInkMuted,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: onRetry,
                icon: Icon(Icons.refresh_rounded),
                label: Text(retryLabel),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back_rounded),
                label: Text(backLabel),
                style:
                    TextButton.styleFrom(foregroundColor: palette.goldBright),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
