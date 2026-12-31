import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controller.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';
import 'project_detail_screen.dart';

class ChatScreen extends StatefulWidget {
  final AppController controller;

  const ChatScreen({super.key, required this.controller});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  String? _lastConversationId;
  int _lastMessageCount = 0;
  bool _lastWasGenerating = false;

  AppController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _input.addListener(_onInputChanged);
    controller.addListener(_onControllerChanged);
    _syncTracking();
  }

  @override
  void dispose() {
    _input.removeListener(_onInputChanged);
    controller.removeListener(_onControllerChanged);
    _input.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onInputChanged() {
    if (mounted) setState(() {});
  }

  void _syncTracking() {
    final conversation = controller.currentConversation;
    _lastConversationId = conversation?.id;
    _lastMessageCount = conversation?.messages.length ?? 0;
    _lastWasGenerating = controller.isGenerating;
  }

  void _onControllerChanged() {
    final conversation = controller.currentConversation;
    final count = conversation?.messages.length ?? 0;
    final generating = controller.isGenerating;
    final changed = _lastConversationId != conversation?.id ||
        _lastMessageCount != count ||
        generating != _lastWasGenerating;
    _lastConversationId = conversation?.id;
    _lastMessageCount = count;
    _lastWasGenerating = generating;
    if (changed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _scrollToBottom();
      });
    }
  }

  void _scrollToBottom() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _sendFromInput() {
    final text = _input.text.trim();
    if (text.isEmpty || controller.isGenerating) return;
    if (controller.haptics) HapticFeedback.lightImpact();
    _input.clear();
    controller.sendMessage(text);
  }

  void _sendPrompt(String prompt) {
    if (controller.isGenerating) return;
    if (controller.haptics) HapticFeedback.lightImpact();
    controller.sendMessage(prompt);
  }

  void _newConversation() {
    if (controller.isGenerating) return;
    if (controller.haptics) HapticFeedback.selectionClick();
    controller.newConversation();
    _input.clear();
    _focusNode.unfocus();
  }

  void _saveDraft() {
    if (controller.isGenerating) return;
    FocusScope.of(context).unfocus();
    if (controller.haptics) HapticFeedback.mediumImpact();
    final saved = controller.saveCurrentDraft();
    if (saved == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم حفظ «${saved.name}» في مشاريعك.'),
        action: SnackBarAction(
          label: 'عرض',
          onPressed: () => _openProject(saved),
        ),
      ),
    );
  }

  void _focusForEdit() {
    if (_input.text.trim().isEmpty) {
      _input.text = 'أضف ';
      _input.selection = TextSelection.collapsed(offset: _input.text.length);
    }
    _focusNode.requestFocus();
  }

  void _openProject(AppProject project) {
    if (!mounted) return;
    if (controller.haptics) HapticFeedback.selectionClick();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ProjectDetailScreen(
          controller: controller,
          project: project,
        ),
      ),
    );
  }

  Future<void> _openConversationsSheet() async {
    if (controller.isGenerating) return;
    if (controller.haptics) HapticFeedback.selectionClick();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: scheme.surfaceContainerLow,
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.55,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          snap: true,
          snapSizes: const [0.55, 0.9],
          builder: (context, scrollController) {
            return ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final conversations = controller.conversations;
                final currentId = controller.currentConversation?.id;
                return ListView(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              'المحادثات المحفوظة',
                              style: theme.textTheme.titleLarge,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'إغلاق',
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ارجع إلى أي محادثة سابقة، أو ابدأ محادثة جديدة.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _NewChatTile(
                      onTap: () {
                        if (controller.haptics) {
                          HapticFeedback.selectionClick();
                        }
                        Navigator.of(sheetContext).pop();
                        controller.newConversation();
                        _input.clear();
                        _focusNode.unfocus();
                      },
                    ),
                    const SizedBox(height: 8),
                    if (conversations.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 32),
                        child: Column(
                          children: [
                            Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 32,
                              color: scheme.onSurfaceVariant,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'لا توجد محادثات محفوظة بعد.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      for (final conversation in conversations)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _ConversationTile(
                            conversation: conversation,
                            selected: conversation.id == currentId,
                            onTap: () {
                              if (controller.haptics) {
                                HapticFeedback.selectionClick();
                              }
                              Navigator.of(sheetContext).pop();
                              controller.selectConversation(conversation.id);
                              _input.clear();
                              _focusNode.unfocus();
                            },
                          ),
                        ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final conversation = controller.currentConversation;
    final messages =
        conversation?.messages ?? const <ChatMessage>[];
    final draft = conversation?.draft;
    final savedProject = conversation?.projectId == null
        ? null
        : controller.projectById(conversation!.projectId);
    final generating = controller.isGenerating;
    final showPlan =
        !generating && (draft != null || savedProject != null);
    final extraLoading = generating ? 1 : 0;
    final extraPlan = showPlan ? 1 : 0;
    final totalItems = messages.length + extraLoading + extraPlan;
    final canSend = _input.text.trim().isNotEmpty && !generating;

    return Scaffold(
      appBar: AppBar(
        title: const Text('المنشئ'),
        actions: [
          IconButton(
            tooltip: 'المحادثات المحفوظة',
            onPressed: generating ? null : _openConversationsSheet,
            icon: const Icon(Icons.history_rounded),
          ),
          IconButton(
            tooltip: 'محادثة جديدة',
            onPressed: generating ? null : _newConversation,
            icon: const Icon(Icons.add_comment_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty && !generating
                ? _EmptyChat(
                    level: controller.level,
                    onIdea: _sendPrompt,
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: totalItems,
                    itemBuilder: (context, index) {
                      if (index < messages.length) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _MessageBubble(message: messages[index]),
                        );
                      }
                      if (generating && index == messages.length) {
                        return const Padding(
                          padding: EdgeInsets.only(bottom: 12),
                          child: _GeneratingBubble(),
                        );
                      }
                      final project = savedProject ?? draft;
                      if (project == null) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 4, bottom: 8),
                        child: _PlanCard(
                          project: project,
                          isDraft: draft != null && savedProject == null,
                          onSave: _saveDraft,
                          onEditRequest: _focusForEdit,
                          onOpen: () => _openProject(project),
                        ),
                      );
                    },
                  ),
          ),
          _Composer(
            controller: _input,
            focusNode: _focusNode,
            enabled: !generating,
            canSend: canSend,
            onSend: _sendFromInput,
          ),
        ],
      ),
    );
  }
}

class _EmptyChat extends StatelessWidget {
  final ExperienceLevel level;
  final ValueChanged<String> onIdea;

  const _EmptyChat({required this.level, required this.onIdea});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final ideas = promptIdeasFor(level);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.auto_awesome_rounded,
              size: 38,
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'ما الذي تريد بناءه اليوم؟',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'صف فكرتك بجملة واحدة، وسنجهّز لك خطة أولية تشمل الاسم والمزايا والشاشات.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(level.icon, size: 18, color: scheme.onSecondaryContainer),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'أسلوب مناسب لـ: ${level.title}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSecondaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text('أفكار سريعة', style: theme.textTheme.titleMedium),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final idea in ideas)
                  ActionChip(
                    avatar: Text(
                      idea.emoji,
                      textScaler: TextScaler.noScaling,
                      style: const TextStyle(fontSize: 16),
                    ),
                    label: Text(idea.title),
                    onPressed: () => onIdea(idea.prompt),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isUser = message.isUser;
    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.84,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: isUser ? scheme.primary : scheme.surfaceContainerHigh,
            borderRadius: BorderRadiusDirectional.only(
              topStart: const Radius.circular(20),
              topEnd: const Radius.circular(20),
              bottomStart: Radius.circular(isUser ? 20 : 6),
              bottomEnd: Radius.circular(isUser ? 6 : 20),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!isUser)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.auto_awesome_rounded,
                        size: 16,
                        color: scheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'BuildAI',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              Text(
                message.text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isUser ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GeneratingBubble extends StatelessWidget {
  const _GeneratingBubble();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: const BorderRadiusDirectional.only(
            topStart: Radius.circular(20),
            topEnd: Radius.circular(20),
            bottomStart: Radius.circular(6),
            bottomEnd: Radius.circular(20),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 16,
                  color: scheme.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'أجهّز خطة تطبيقك...',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const _SkeletonBar(widthFactor: 1),
            const SizedBox(height: 8),
            const _SkeletonBar(widthFactor: 0.78),
            const SizedBox(height: 8),
            const _SkeletonBar(widthFactor: 0.9),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  final double widthFactor;

  const _SkeletonBar({required this.widthFactor});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        height: 12,
        decoration: BoxDecoration(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final AppProject project;
  final bool isDraft;
  final VoidCallback onSave;
  final VoidCallback onEditRequest;
  final VoidCallback onOpen;

  const _PlanCard({
    required this.project,
    required this.isDraft,
    required this.onSave,
    required this.onEditRequest,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final statusColor = isDraft ? scheme.primary : scheme.success;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  project.category.emoji,
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(fontSize: 24, height: 1),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isDraft
                              ? Icons.edit_note_rounded
                              : Icons.check_circle_rounded,
                          size: 16,
                          color: statusColor,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            isDraft ? 'مسودة جاهزة للحفظ' : 'مشروع محفوظ',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      project.name,
                      style: theme.textTheme.titleLarge,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      project.tagline,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              MetaPill(
                icon: project.category.icon,
                label: project.category.label,
              ),
              MetaPill(
                icon: Icons.smartphone_outlined,
                label: '${project.screens.length} شاشات',
              ),
              MetaPill(
                icon: Icons.checklist_rounded,
                label: '${project.features.length} مزايا',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('المزايا المقترحة', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          for (final feature in project.features)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(feature, style: theme.textTheme.bodyMedium),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Text('الشاشات', style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final screen in project.screens)
                MetaPill(
                  icon: Icons.smartphone_outlined,
                  label: screen.title,
                ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.palette_outlined,
                  size: 20,
                  color: scheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    project.style,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (isDraft)
                FilledButton.icon(
                  onPressed: onSave,
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: const Text('حفظ المشروع'),
                )
              else
                FilledButton.icon(
                  onPressed: onOpen,
                  icon: const Icon(Icons.open_in_new_rounded),
                  label: const Text('عرض المشروع'),
                ),
              OutlinedButton.icon(
                onPressed: onEditRequest,
                icon: const Icon(Icons.edit_outlined),
                label: Text(isDraft ? 'تعديل الطلب' : 'طلب تعديل'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final bool canSend;
  final VoidCallback onSend;

  const _Composer({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.canSend,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        border: Border(
          top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.7)),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              enabled: enabled,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) {
                if (canSend) onSend();
              },
              decoration: InputDecoration(
                hintText: enabled ? 'صف تطبيقك هنا...' : 'أجهّز الرد الآن...',
                isDense: true,
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            tooltip: 'إرسال',
            onPressed: canSend ? onSend : null,
            icon: const Icon(Icons.arrow_upward_rounded),
          ),
        ],
      ),
    );
  }
}

class _NewChatTile extends StatelessWidget {
  final VoidCallback onTap;

  const _NewChatTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      color: scheme.primaryContainer,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(Icons.add_comment_outlined, color: scheme.onPrimaryContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'محادثة جديدة',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'ابدأ بوصف فكرة تطبيق جديد.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.86),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final ChatConversation conversation;
  final bool selected;
  final VoidCallback onTap;

  const _ConversationTile({
    required this.conversation,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final lastMessage = conversation.messages.isEmpty
        ? 'محادثة جديدة'
        : conversation.messages.last.text.replaceAll('\n', ' ');
    return Card(
      color: selected ? scheme.secondaryContainer : scheme.surfaceContainerLow,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: selected
                      ? scheme.onSecondaryContainer.withValues(alpha: 0.12)
                      : scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.chat_bubble_outline_rounded,
                  size: 22,
                  color: selected
                      ? scheme.onSecondaryContainer
                      : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      conversation.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: selected
                            ? scheme.onSecondaryContainer
                            : scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      lastMessage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: selected
                            ? scheme.onSecondaryContainer.withValues(alpha: 0.82)
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatRelativeDate(conversation.updatedAt),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: selected
                            ? scheme.onSecondaryContainer.withValues(alpha: 0.82)
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Icon(
                    Icons.check_circle_rounded,
                    size: 20,
                    color: scheme.onSecondaryContainer,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
