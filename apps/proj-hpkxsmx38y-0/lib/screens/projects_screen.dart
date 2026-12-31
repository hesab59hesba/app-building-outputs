import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../controller.dart';
import '../models.dart';
import '../widgets.dart';
import 'project_detail_screen.dart';

class ProjectsScreen extends StatefulWidget {
  final AppController controller;

  const ProjectsScreen({super.key, required this.controller});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  AppCategory? _filter;

  AppController get controller => widget.controller;

  void _newProject() {
    if (controller.haptics) HapticFeedback.mediumImpact();
    controller.newConversation();
  }

  void _openProject(AppProject project) {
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

  void _selectFilter(AppCategory? category) {
    if (controller.haptics) HapticFeedback.selectionClick();
    setState(() => _filter = category);
  }

  @override
  Widget build(BuildContext context) {
    final all = controller.projects;
    final filtered = _filter == null
        ? all
        : all.where((project) => project.category == _filter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('المشاريع')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _newProject,
                icon: const Icon(Icons.add_rounded),
                label: const Text('مشروع جديد'),
              ),
            ),
          ),
            if (all.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('الكل'),
                        selected: _filter == null,
                        onSelected: (_) => _selectFilter(null),
                      ),
                      for (final category in AppCategory.values) ...[
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(category.label),
                          selected: _filter == category,
                          onSelected: (_) => _selectFilter(category),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            Expanded(
              child: all.isEmpty
                  ? EmptyState(
                      icon: Icons.folder_open_rounded,
                      title: 'لا توجد مشاريع بعد',
                      message:
                          'ابدأ بوصف فكرتك في المنشئ، ثم احفظ أول خطة تطبيق لتظهر هنا.',
                      actionLabel: 'ابدأ أول مشروع',
                      onAction: _newProject,
                    )
                  : filtered.isEmpty
                      ? EmptyState(
                          icon: Icons.filter_alt_off_outlined,
                          title: 'لا مشاريع في هذا التصنيف',
                          message:
                              'جرّب تصنيفًا آخر، أو اعرض جميع مشاريعك المحفوظة.',
                          actionLabel: 'عرض جميع المشاريع',
                          actionIcon: Icons.grid_view_rounded,
                          onAction: () => _selectFilter(null),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final project = filtered[index];
                            return ProjectCard(
                              project: project,
                              onTap: () => _openProject(project),
                            );
                          },
                        ),
            ),
        ],
      ),
    );
  }
}
