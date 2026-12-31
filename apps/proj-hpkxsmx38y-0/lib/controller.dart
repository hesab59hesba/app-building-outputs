import 'package:flutter/foundation.dart';

import 'models.dart';

class _FeatureRule {
  final List<String> keywords;
  final String feature;

  const _FeatureRule(this.keywords, this.feature);
}

const List<_FeatureRule> _featureRules = [
  _FeatureRule(['إشعار', 'اشعار', 'تنبيه'], 'إشعارات فورية'),
  _FeatureRule(['تذكير', 'تذكيرات'], 'تذكيرات ذكية'),
  _FeatureRule(
    ['تقرير', 'تقارير', 'إحصائ', 'احصائ', 'رسوم بيانية'],
    'تقارير وإحصائيات واضحة',
  ),
  _FeatureRule(
    ['لوحة تحكم', 'لوحة للمدرب', 'لوحة متابعة', 'لوحة تقارير'],
    'لوحة تحكم مبسطة',
  ),
  _FeatureRule(['دفع', 'فيزا', 'مدى', 'بطاقة'], 'دفع آمن ومتعدد الخيارات'),
  _FeatureRule(
    ['خريطة', 'خرائط', 'فروع', 'فرع'],
    'عرض الفروع على الخريطة',
  ),
  _FeatureRule(
    ['تقييم', 'تقييمات', 'مراجعات'],
    'تقييمات وآراء العملاء',
  ),
  _FeatureRule(['توصيل', 'شحن'], 'تتبع التوصيل والطلبات'),
  _FeatureRule(['سلة', 'شراء'], 'سلة شراء سلسة'),
  _FeatureRule(['بحث', 'فلترة', 'تصفية'], 'بحث وتصفية سريعة'),
  _FeatureRule(['مفضلة', 'مفضلات'], 'قائمة مفضلة'),
  _FeatureRule(['صلاحي', 'فريق', 'موظف'], 'إدارة الصلاحيات والفريق'),
  _FeatureRule(['نسخ احتياطي', 'مزامنة'], 'نسخ احتياطي ومزامنة'),
  _FeatureRule(['مخزون'], 'إدارة المخزون والكميات'),
  _FeatureRule(['عملاء', 'عميل'], 'سجل العملاء والتواصل'),
  _FeatureRule(['لغة عربية', 'بالعربية', 'عربي'], 'دعم كامل للغة العربية'),
  _FeatureRule(['حجز', 'حجوزات'], 'حجز المواعيد بسهولة'),
  _FeatureRule(['عروض', 'كوبون', 'خصم'], 'عروض وكوبونات'),
  _FeatureRule(['دردشة', 'محادثة', 'دعم فني'], 'دعم مباشر عبر المحادثة'),
  _FeatureRule(['شهادة', 'شهادات'], 'شهادات عند إكمال الدورة'),
  _FeatureRule(['أهداف', 'ادخار'], 'أهداف قابلة للتتبّع'),
  _FeatureRule(['نوم'], 'متابعة جودة النوم'),
  _FeatureRule(['ماء', 'مياه'], 'تتبّع شرب الماء'),
  _FeatureRule(['وزن'], 'متابعة الوزن'),
  _FeatureRule(['تمارين', 'رياضة'], 'خطط تمارين قصيرة'),
];

const Map<AppCategory, List<String>> _categoryKeywords = {
  AppCategory.store: [
    'متجر',
    'بيع',
    'منتجات',
    'سلة',
    'توصيل',
    'شحن',
    'تجارة',
    'سوق',
    'مخبز',
    'قهوة',
    'أزياء',
    'ملابس',
    'طلبات',
  ],
  AppCategory.finance: [
    'مالي',
    'مالية',
    'مصاريف',
    'مصروف',
    'ميزانية',
    'فواتير',
    'فاتورة',
    'محاسبة',
    'رصيد',
    'ادخار',
    'دخل',
    'محفظة',
  ],
  AppCategory.education: [
    'كورس',
    'دورة',
    'دورات',
    'تعلّم',
    'تعلم',
    'تعليم',
    'دراسة',
    'لغة',
    'طلاب',
    'مدرسة',
    'اختبار',
    'تدريب',
    'محتوى',
  ],
  AppCategory.booking: [
    'حجز',
    'حجوزات',
    'موعد',
    'مواعيد',
    'عياد',
    'مطعم',
    'فندق',
    'صالون',
    'تذكرة',
    'تذاكر',
    'جدولة',
  ],
  AppCategory.health: [
    'عادة',
    'عادات',
    'عادتي',
    'لياقة',
    'رياضة',
    'صحة',
    'صحي',
    'نوم',
    'وزن',
    'تغذية',
    'تمارين',
    'ماء',
    'مياه',
  ],
  AppCategory.other: [
    'مهمة',
    'مهام',
    'إنتاجية',
    'انتاجية',
    'تنظيم',
    'ملاحظات',
    'أفكار',
    'افكار',
  ],
};

class AppController extends ChangeNotifier {
  final List<AppProject> _projects = [];
  final List<ChatConversation> _conversations = [];

  int _tabIndex = 0;
  ExperienceLevel _level = ExperienceLevel.beginner;
  int _paletteIndex = 0;
  DetailLevel _detailLevel = DetailLevel.balanced;
  bool _haptics = true;
  String? _currentConversationId;
  String? _generatingConversationId;
  bool _disposed = false;
  int _counter = 0;

  AppController() {
    _seedProjects();
  }

  int get tabIndex => _tabIndex;
  ExperienceLevel get level => _level;
  int get paletteIndex => _paletteIndex;
  AppPaletteOption get palette => appPalettes[_paletteIndex];
  DetailLevel get detailLevel => _detailLevel;
  bool get haptics => _haptics;
  bool get isGenerating => _generatingConversationId != null;

  List<AppProject> get projects {
    final list = List<AppProject>.of(_projects);
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  List<ChatConversation> get conversations {
    final list = List<ChatConversation>.of(_conversations);
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  ChatConversation? get currentConversation =>
      _conversationById(_currentConversationId);

  AppProject? projectById(String? id) => _projectById(id);

  void setTab(int index) {
    if (_tabIndex == index) return;
    _tabIndex = index;
    notifyListeners();
  }

  void setLevel(ExperienceLevel value) {
    if (_level == value) return;
    _level = value;
    notifyListeners();
  }

  void setPaletteIndex(int value) {
    if (value < 0 || value >= appPalettes.length || _paletteIndex == value) {
      return;
    }
    _paletteIndex = value;
    notifyListeners();
  }

  void setDetailLevel(DetailLevel value) {
    if (_detailLevel == value) return;
    _detailLevel = value;
    notifyListeners();
  }

  void setHaptics(bool value) {
    if (_haptics == value) return;
    _haptics = value;
    notifyListeners();
  }

  void resetPreferences() {
    _level = ExperienceLevel.beginner;
    _paletteIndex = 0;
    _detailLevel = DetailLevel.balanced;
    _haptics = true;
    notifyListeners();
  }

  void newConversation() {
    _tabIndex = 2;
    if (_generatingConversationId != null) {
      notifyListeners();
      return;
    }
    _currentConversationId = null;
    notifyListeners();
  }

  void startFromIdea(String prompt) {
    final text = prompt.trim();
    if (text.isEmpty) return;
    _tabIndex = 2;
    if (_generatingConversationId != null) {
      notifyListeners();
      return;
    }
    _currentConversationId = null;
    sendMessage(text);
  }

  void selectConversation(String id) {
    if (_generatingConversationId != null) return;
    if (_conversationById(id) == null) return;
    _currentConversationId = id;
    _tabIndex = 2;
    notifyListeners();
  }

  Future<void> sendMessage(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || _generatingConversationId != null) return;

    final now = DateTime.now();
    final conversation = _ensureConversation(text, now);
    final conversationId = conversation.id;
    conversation.messages.add(
      ChatMessage(id: _nextId('m'), text: text, isUser: true, createdAt: now),
    );
    conversation.updatedAt = now;
    _generatingConversationId = conversationId;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (_disposed) return;

    final target = _conversationById(conversationId);
    if (target == null) {
      _generatingConversationId = null;
      notifyListeners();
      return;
    }

    final replyNow = DateTime.now();
    final linkedProject =
        target.projectId == null ? null : _projectById(target.projectId!);
    if (target.projectId != null && linkedProject == null) {
      target.projectId = null;
    }
    final base = linkedProject ?? target.draft;
    final wasUpdate = base != null;
    final plan = _buildPlan(
      prompt: text,
      base: base,
      id: base?.id ?? _nextId('p'),
      createdAt: base?.createdAt ?? replyNow,
      now: replyNow,
    );

    final changed = base == null ||
        plan.name != base.name ||
        !listEquals(plan.features, base.features) ||
        !listEquals(
          plan.screens.map((screen) => screen.title).toList(),
          base.screens.map((screen) => screen.title).toList(),
        ) ||
        plan.style != base.style;

    if (linkedProject != null) {
      final index = _projects.indexWhere((p) => p.id == linkedProject.id);
      if (index == -1) {
        target.draft = plan;
      } else {
        _projects[index] = plan;
      }
    } else {
      target.draft = plan;
    }

    if (!wasUpdate) {
      target.title = plan.name;
    }

    target.messages.add(
      ChatMessage(
        id: _nextId('m'),
        text: _replyFor(
          plan: plan,
          wasUpdate: wasUpdate,
          saved: linkedProject != null,
          changed: changed,
        ),
        isUser: false,
        createdAt: replyNow,
      ),
    );
    target.updatedAt = replyNow;
    _generatingConversationId = null;
    notifyListeners();
  }

  AppProject? saveCurrentDraft() {
    final conversation = currentConversation;
    final draft = conversation?.draft;
    if (conversation == null || draft == null) return null;

    final now = DateTime.now();
    final project = draft.copyWith(updatedAt: now);
    _projects.insert(0, project);
    conversation.projectId = project.id;
    conversation.draft = null;
    conversation.title = project.name;
    conversation.updatedAt = now;
    notifyListeners();
    return project;
  }

  void deleteProject(String id) {
    _projects.removeWhere((project) => project.id == id);
    for (final conversation in _conversations) {
      if (conversation.projectId == id) {
        conversation.projectId = null;
      }
    }
    notifyListeners();
  }

  void openProjectChat(String projectId) {
    final project = _projectById(projectId);
    if (project == null) return;

    if (_generatingConversationId == null) {
      final linked = _conversations
          .where((conversation) => conversation.projectId == projectId)
          .toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

      if (linked.isNotEmpty) {
        _currentConversationId = linked.first.id;
      } else {
        final now = DateTime.now();
        final conversation = ChatConversation(
          id: _nextId('c'),
          title: project.name,
          createdAt: now,
          updatedAt: now,
          projectId: project.id,
          messages: [
            ChatMessage(
              id: _nextId('m'),
              text:
                  'هذا مشروعك «${project.name}». أخبرني بما تريد تعديله أو إضافته وسأحدّث الخطة.',
              isUser: false,
              createdAt: now,
            ),
          ],
        );
        _conversations.insert(0, conversation);
        _currentConversationId = conversation.id;
      }
    }

    _tabIndex = 2;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  ChatConversation? _conversationById(String? id) {
    if (id == null) return null;
    for (final conversation in _conversations) {
      if (conversation.id == id) return conversation;
    }
    return null;
  }

  AppProject? _projectById(String? id) {
    if (id == null) return null;
    for (final project in _projects) {
      if (project.id == id) return project;
    }
    return null;
  }

  ChatConversation _ensureConversation(String text, DateTime now) {
    final current = _conversationById(_currentConversationId);
    if (current != null) return current;

    final conversation = ChatConversation(
      id: _nextId('c'),
      title: _titleFromPrompt(text),
      createdAt: now,
      updatedAt: now,
    );
    _conversations.insert(0, conversation);
    _currentConversationId = conversation.id;
    return conversation;
  }

  String _nextId(String prefix) {
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_counter++}';
  }

  void _seedProjects() {
    final now = DateTime.now();
    _projects.addAll([
      _buildPlan(
        prompt:
            'تطبيق لتتبّع العادات اليومية اسمه خطوة مع إحصائيات وتذكيرات',
        base: null,
        id: 'sample-habit',
        createdAt: now.subtract(const Duration(days: 4)),
        now: now.subtract(const Duration(hours: 5)),
        isSample: true,
      ),
      _buildPlan(
        prompt:
            'أريد متجرًا اسمه ركن البيت لبيع المنتجات المنزلية مع سلة شراء وتوصيل',
        base: null,
        id: 'sample-store',
        createdAt: now.subtract(const Duration(days: 3)),
        now: now.subtract(const Duration(days: 1, hours: 2)),
        isSample: true,
      ),
    ]);
  }

  AppProject _buildPlan({
    required String prompt,
    required AppProject? base,
    required String id,
    required DateTime createdAt,
    required DateTime now,
    bool isSample = false,
  }) {
    final isUpdate = base != null;
    final category = base?.category ?? _detectCategory(prompt);
    final name = _extractName(prompt) ?? base?.name ?? category.defaultName;
    final ruleMatched = _featureRules.any(
      (rule) => rule.keywords.any(prompt.contains),
    );
    final requested = _requestedFeatures(prompt, base?.features ?? const []);
    final features = <String>[];

    void addFeature(String value) {
      final feature = value.trim();
      if (feature.isNotEmpty && !features.contains(feature)) {
        features.add(feature);
      }
    }

    if (base == null) {
      final seeds = category.featureSeeds;
      final limit = _detailLevel.featureLimit;
      for (final feature in seeds.take(2)) {
        addFeature(feature);
      }
      for (final feature in requested) {
        addFeature(feature);
      }
      addFeature(_levelFeature());
      for (final feature in seeds.skip(2)) {
        addFeature(feature);
      }
      if (features.length < limit) {
        for (final feature in _extraFeatures(category)) {
          addFeature(feature);
        }
      }
      while (features.length > limit) {
        features.removeLast();
      }
    } else {
      for (final feature in base.features) {
        addFeature(feature);
      }
      for (final feature in requested) {
        addFeature(feature);
      }
      if (requested.isEmpty && !ruleMatched) {
        final custom = _customFollowUpFeature(prompt);
        if (custom != null) addFeature(custom);
      }
      if (features.length == base.features.length) {
        addFeature(_levelFeature());
      }
    }

    final screens = List<AppScreen>.of(
      base?.screens ??
          category.screenSeeds.take(_detailLevel.screenLimit).toList(),
    );
    if (isUpdate && _asksForDashboard(prompt)) {
      if (!screens.any((screen) => screen.title.contains('لوحة'))) {
        screens.add(
          const AppScreen('لوحة التحكم', 'متابعة الأداء وإدارة المحتوى'),
        );
      }
    }

    final firstFeature =
        features.isNotEmpty ? features.first : category.tagline;
    final style =
        'اتجاه Material 3 حديث: بطاقات مستديرة، تباعد مريح، لوحة ${palette.name}، وأسطح هادئة مع حركات انتقال ناعمة.';

    return AppProject(
      id: id,
      name: name,
      tagline: category.tagline,
      description:
          'تطبيق من فئة ${category.label} صُمّم ليناسب ${_level.audience}، ويركّز على $firstFeature مع تجربة عربية واضحة وسهلة.',
      category: category,
      features: features,
      screens: screens,
      style: style,
      createdAt: createdAt,
      updatedAt: now,
      isSample: isSample,
    );
  }

  List<String> _requestedFeatures(String prompt, List<String> existing) {
    final result = <String>[];
    for (final rule in _featureRules) {
      if (!rule.keywords.any(prompt.contains)) continue;
      final covered = existing.any(
        (feature) => rule.keywords.any(feature.contains),
      );
      if (!covered && !result.contains(rule.feature)) {
        result.add(rule.feature);
      }
    }
    return result;
  }

  AppCategory _detectCategory(String prompt) {
    AppCategory best = AppCategory.other;
    var bestScore = 0;
    for (final category in const [
      AppCategory.store,
      AppCategory.finance,
      AppCategory.education,
      AppCategory.booking,
      AppCategory.health,
      AppCategory.other,
    ]) {
      final keywords = _categoryKeywords[category] ?? const [];
      final score = keywords.where(prompt.contains).length;
      if (score > bestScore) {
        best = category;
        bestScore = score;
      }
    }
    return best;
  }

  String? _extractName(String prompt) {
    final match = RegExp(
      r'''(?:اسمه|اسمها|اسم التطبيق|اسم المشروع|بعنوان|يدعى|تدعى|يسمى|تسمى)\s+[«"“]?([^،,.!؟\n»"”]{2,48})''',
    ).firstMatch(prompt);
    if (match == null) return null;

    final raw = match.group(1)!.trim();
    const stopWords = {'مع', 'عبارة', 'وهو', 'وهي', 'الذي', 'التي', 'لـ'};
    const stopPrefixes = [
      'لبيع',
      'لتتبع',
      'لتتبّع',
      'لحجز',
      'لتنظيم',
      'لإدارة',
      'لطلب',
      'للطلب',
      'لإنشاء',
      'لصناعة',
      'لمتابعة',
      'لإضافة',
      'لشراء',
      'لعرض',
    ];
    final words = <String>[];
    for (final word in raw.split(RegExp(r'\s+'))) {
      final clean = word.replaceAll(RegExp(r'^[«"“]+|[»"”]+$'), '');
      if (clean.isEmpty) continue;
      if (words.isNotEmpty &&
          (stopWords.contains(clean) ||
              stopPrefixes.any((prefix) => clean.startsWith(prefix)))) {
        break;
      }
      words.add(clean);
      if (words.length == 4) break;
    }

    final name = words.join(' ').trim();
    if (name.length < 2) return null;
    return name.length > 32 ? '${name.substring(0, 32)}…' : name;
  }

  String? _customFollowUpFeature(String prompt) {
    final cleanedPrompt = prompt.replaceAll(RegExp(r'[.!؟?،,]+$'), '').trim();
    final addMatch = RegExp(
      r'(?:أضف لي|أضيفي|أضف|اضف|إضافة|اضافة)\s+(.+)',
    ).firstMatch(cleanedPrompt);
    final wantMatch = RegExp(
      r'(?:أريد|أحتاج)\s+(?:إضافة\s+)?((?:نظام|ميزة|خاصية|قسم|شاشة|صفحة|لوحة|دعم|خيار|خيارات)\s+.+)',
    ).firstMatch(cleanedPrompt);
    var value = addMatch?.group(1) ?? wantMatch?.group(1);
    if (value == null) return null;

    value = value.trim();
    if (value.length < 3) return null;
    const starters = [
      'نظام',
      'ميزة',
      'خاصية',
      'قسم',
      'شاشة',
      'صفحة',
      'لوحة',
      'دعم',
      'خيار',
      'إمكانية',
      'إضافة',
    ];
    final startsWithStarter = starters.any(value.startsWith);
    return startsWithStarter ? value : 'إمكانية $value';
  }

  bool _asksForDashboard(String prompt) {
    return prompt.contains('لوحة تحكم') ||
        prompt.contains('لوحة للمدرب') ||
        prompt.contains('لوحة متابعة') ||
        prompt.contains('لوحة تقارير');
  }

  String _levelFeature() => switch (_level) {
        ExperienceLevel.beginner => 'واجهة مبسطة بدون مصطلحات تقنية',
        ExperienceLevel.designer => 'هوية بصرية وحركات انتقال ناعمة',
        ExperienceLevel.developer => 'بنية قابلة للتوسّع وتصدير المواصفات',
        ExperienceLevel.business => 'لوحة متابعة عملية لأداء المشروع',
      };

  List<String> _extraFeatures(AppCategory category) => switch (category) {
        AppCategory.store => const ['بحث وتصفية سريعة'],
        AppCategory.health => const ['سجل يومي بسيط'],
        AppCategory.education => const ['شهادات عند إكمال الدورة'],
        AppCategory.booking => const ['إعادة الحجز بسرعة'],
        AppCategory.finance => const ['تصدير كشف بسيط'],
        AppCategory.other => const ['مزامنة بين الأجهزة'],
      };

  String _replyFor({
    required AppProject plan,
    required bool wasUpdate,
    required bool saved,
    required bool changed,
  }) {
    if (!wasUpdate) {
      return 'فهمت فكرتك 👌\nجهّزت لك مسودة تطبيق «${plan.name}» تناسب ${_level.audience}. راجع الخطة بالأسفل، واطلب أي تعديل قبل الحفظ.';
    }
    if (!changed) {
      return 'الميزة التي طلبتها موجودة بالفعل في «${plan.name}» ✅\nجرّب طلبًا مختلفًا أو راجع الخطة بالأسفل.';
    }
    if (saved) {
      return 'تم تحديث مشروع «${plan.name}» بناءً على طلبك ✨\nستجد المواصفات الجديدة بالأسفل وفي صفحة المشروع.';
    }
    return 'حدّثت مسودة «${plan.name}» بناءً على طلبك ✨\nراجع التغييرات بالأسفل، ثم احفظ المشروع عندما يكون جاهزًا.';
  }

  String _titleFromPrompt(String text) {
    final clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.length <= 32) return clean;
    return '${clean.substring(0, 32)}…';
  }
}
