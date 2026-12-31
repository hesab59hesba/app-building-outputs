import 'package:flutter/material.dart';

enum ExperienceLevel { beginner, designer, developer, business }

extension ExperienceLevelX on ExperienceLevel {
  String get label => switch (this) {
        ExperienceLevel.beginner => 'مبتدئ',
        ExperienceLevel.designer => 'مصمم',
        ExperienceLevel.developer => 'مطوّر',
        ExperienceLevel.business => 'صاحب مشروع',
      };

  String get title => switch (this) {
        ExperienceLevel.beginner => 'مبتدئ بدون برمجة',
        ExperienceLevel.designer => 'مصمّم واجهات',
        ExperienceLevel.developer => 'مطوّر تطبيقات',
        ExperienceLevel.business => 'صاحب مشروع صغير',
      };

  String get audience => switch (this) {
        ExperienceLevel.beginner => 'المبتدئين بدون برمجة',
        ExperienceLevel.designer => 'المصمّمين',
        ExperienceLevel.developer => 'المطوّرين',
        ExperienceLevel.business => 'أصحاب المشاريع الصغيرة',
      };

  String get description => switch (this) {
        ExperienceLevel.beginner =>
          'صف فكرتك بالعربية وسنجهّز لك خطة واضحة خطوة بخطوة.',
        ExperienceLevel.designer =>
          'ركّز على الهوية البصرية وتجربة الاستخدام مع تفاصيل حركية أنيقة.',
        ExperienceLevel.developer =>
          'احصل على مواصفات أوضح ومزايا قابلة للتوسّع مع بنية مقترحة.',
        ExperienceLevel.business =>
          'حوّل فكرتك التجارية إلى تطبيق عملي يركّز على العملاء والطلبات.',
      };

  String get fitLabel => switch (this) {
        ExperienceLevel.beginner => 'واجهة بسيطة بدون مصطلحات تقنية',
        ExperienceLevel.designer => 'هوية بصرية وحركة ناعمة',
        ExperienceLevel.developer => 'بنية قابلة للتوسّع ومواصفات أوضح',
        ExperienceLevel.business => 'قيمة عملية وسرعة إطلاق',
      };

  IconData get icon => switch (this) {
        ExperienceLevel.beginner => Icons.auto_awesome_outlined,
        ExperienceLevel.designer => Icons.palette_outlined,
        ExperienceLevel.developer => Icons.code_rounded,
        ExperienceLevel.business => Icons.storefront_outlined,
      };

  String get emoji => switch (this) {
        ExperienceLevel.beginner => '🌱',
        ExperienceLevel.designer => '🎨',
        ExperienceLevel.developer => '🛠️',
        ExperienceLevel.business => '💼',
      };
}

enum AppCategory { store, health, education, booking, finance, other }

extension AppCategoryX on AppCategory {
  String get label => switch (this) {
        AppCategory.store => 'متجر',
        AppCategory.health => 'صحة وعادات',
        AppCategory.education => 'تعليم',
        AppCategory.booking => 'حجوزات',
        AppCategory.finance => 'مالية',
        AppCategory.other => 'إنتاجية',
      };

  String get emoji => switch (this) {
        AppCategory.store => '🛍️',
        AppCategory.health => '🌿',
        AppCategory.education => '🎓',
        AppCategory.booking => '📅',
        AppCategory.finance => '📊',
        AppCategory.other => '✅',
      };

  IconData get icon => switch (this) {
        AppCategory.store => Icons.storefront_outlined,
        AppCategory.health => Icons.favorite_border_rounded,
        AppCategory.education => Icons.school_outlined,
        AppCategory.booking => Icons.event_available_outlined,
        AppCategory.finance => Icons.account_balance_wallet_outlined,
        AppCategory.other => Icons.task_alt_rounded,
      };

  String get defaultName => switch (this) {
        AppCategory.store => 'متجري السهل',
        AppCategory.health => 'رفيق العادات',
        AppCategory.education => 'تعلّم بذكاء',
        AppCategory.booking => 'احجز بسهولة',
        AppCategory.finance => 'مالي بوضوح',
        AppCategory.other => 'مساحتي الذكية',
      };

  String get tagline => switch (this) {
        AppCategory.store => 'تجربة شراء عربية بسيطة وسريعة.',
        AppCategory.health => 'خطوات صغيرة تصنع عادات تدوم.',
        AppCategory.education => 'رحلة تعلّم واضحة وممتعة.',
        AppCategory.booking => 'مواعيدك مؤكدة بخطوات قليلة.',
        AppCategory.finance => 'صورة واضحة لمصاريفك وأهدافك.',
        AppCategory.other => 'تنظيم أفضل ليوم أهدأ.',
      };

  List<String> get featureSeeds => switch (this) {
        AppCategory.store => const [
            'عرض المنتجات بتصنيفات واضحة',
            'سلة شراء وإتمام الطلب',
            'متابعة حالة الطلب',
            'ملف للعميل وعناوينه',
          ],
        AppCategory.health => const [
            'تتبّع العادات اليومية',
            'إحصائيات أسبوعية واضحة',
            'تذكيرات ذكية',
            'أهداف شخصية قابلة للتعديل',
          ],
        AppCategory.education => const [
            'تصفّح الدورات والتصنيفات',
            'متابعة تقدّم التعلّم',
            'اختبارات قصيرة وتطبيقات عملية',
            'مكتبة محتوى قابلة للحفظ',
          ],
        AppCategory.booking => const [
            'عرض الخدمات ومقدميها',
            'اختيار الموعد المناسب',
            'تأكيد الحجز وتذكير به',
            'إدارة الحجوزات السابقة',
          ],
        AppCategory.finance => const [
            'تسجيل المصاريف والدخل',
            'ميزانيات شهرية ذكية',
            'تقارير ورسوم بيانية',
            'أهداف ادخار وتنبيهات',
          ],
        AppCategory.other => const [
            'قوائم مهام قابلة للترتيب',
            'تصنيفات ووسوم مرنة',
            'تذكيرات ذكية',
            'نظرة أسبوعية على الإنجاز',
          ],
      };

  List<AppScreen> get screenSeeds => switch (this) {
        AppCategory.store => const [
            AppScreen('الرئيسية', 'واجهة المتجر والتصنيفات والعروض'),
            AppScreen('المنتجات', 'قائمة المنتجات مع البحث والتصفية'),
            AppScreen('تفاصيل المنتج', 'صور المنتج والخيارات والتقييمات'),
            AppScreen('السلة', 'مراجعة الطلب وإتمام الشراء'),
            AppScreen('حسابي', 'العناوين والطلبات السابقة'),
          ],
        AppCategory.health => const [
            AppScreen('الرئيسية', 'ملخص اليوم والتقدّم'),
            AppScreen('عاداتي', 'قائمة العادات وإضافة عادة جديدة'),
            AppScreen('الإحصائيات', 'رسوم بيانية أسبوعية وشهرية'),
            AppScreen('الإعدادات', 'التذكيرات والتفضيلات'),
          ],
        AppCategory.education => const [
            AppScreen('الرئيسية', 'الدورات المقترحة ومتابعة التعلّم'),
            AppScreen('الدورات', 'تصفّح المكتبة والبحث فيها'),
            AppScreen('تفاصيل الدورة', 'الدروس والاختبارات'),
            AppScreen('تقدّمي', 'الإنجازات والشهادات'),
          ],
        AppCategory.booking => const [
            AppScreen('الرئيسية', 'الخدمات والأكثر طلبًا'),
            AppScreen('الخدمات', 'تفاصيل الخدمة ومقدميها'),
            AppScreen('الحجز', 'اختيار التاريخ والوقت والتأكيد'),
            AppScreen('مواعيدي', 'الحجوزات القادمة والسابقة'),
          ],
        AppCategory.finance => const [
            AppScreen('الرئيسية', 'ملخص الرصيد والمصاريف'),
            AppScreen('العمليات', 'إضافة وتصنيف المصاريف'),
            AppScreen('التقارير', 'رسوم بيانية ومقارنات'),
            AppScreen('الأهداف', 'خطط الادخار والتقدّم'),
          ],
        AppCategory.other => const [
            AppScreen('الرئيسية', 'ملخص المهام والمواعيد'),
            AppScreen('المهام', 'إضافة المهام وترتيبها'),
            AppScreen('التقويم', 'عرض أسبوعي وشهري'),
            AppScreen('الإعدادات', 'التذكيرات والتفضيلات'),
          ],
      };
}

enum DetailLevel { concise, balanced, detailed }

extension DetailLevelX on DetailLevel {
  String get label => switch (this) {
        DetailLevel.concise => 'مختصر',
        DetailLevel.balanced => 'متوازن',
        DetailLevel.detailed => 'مفصّل',
      };

  int get featureLimit => switch (this) {
        DetailLevel.concise => 4,
        DetailLevel.balanced => 5,
        DetailLevel.detailed => 6,
      };

  int get screenLimit => switch (this) {
        DetailLevel.concise => 3,
        DetailLevel.balanced => 4,
        DetailLevel.detailed => 5,
      };
}

class AppPaletteOption {
  final String name;
  final Color seed;

  const AppPaletteOption({required this.name, required this.seed});
}

const List<AppPaletteOption> appPalettes = [
  AppPaletteOption(name: 'بنفسجي', seed: Color(0xFF6750A4)),
  AppPaletteOption(name: 'أزرق', seed: Color(0xFF0B57D0)),
  AppPaletteOption(name: 'أخضر', seed: Color(0xFF006C4C)),
  AppPaletteOption(name: 'برتقالي', seed: Color(0xFF9A4600)),
];

class AppScreen {
  final String title;
  final String purpose;

  const AppScreen(this.title, this.purpose);
}

class AppProject {
  final String id;
  final String name;
  final String tagline;
  final String description;
  final AppCategory category;
  final List<String> features;
  final List<AppScreen> screens;
  final String style;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSample;

  const AppProject({
    required this.id,
    required this.name,
    required this.tagline,
    required this.description,
    required this.category,
    required this.features,
    required this.screens,
    required this.style,
    required this.createdAt,
    required this.updatedAt,
    this.isSample = false,
  });

  AppProject copyWith({
    String? name,
    String? tagline,
    String? description,
    AppCategory? category,
    List<String>? features,
    List<AppScreen>? screens,
    String? style,
    DateTime? updatedAt,
  }) {
    return AppProject(
      id: id,
      name: name ?? this.name,
      tagline: tagline ?? this.tagline,
      description: description ?? this.description,
      category: category ?? this.category,
      features: features ?? this.features,
      screens: screens ?? this.screens,
      style: style ?? this.style,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSample: isSample,
    );
  }
}

class ChatMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime createdAt;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.createdAt,
  });
}

class ChatConversation {
  final String id;
  String title;
  final List<ChatMessage> messages;
  String? projectId;
  AppProject? draft;
  final DateTime createdAt;
  DateTime updatedAt;

  ChatConversation({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    List<ChatMessage>? messages,
    this.projectId,
    this.draft,
  }) : messages = messages ?? [];
}

class PromptIdea {
  final String title;
  final String prompt;
  final String emoji;
  final AppCategory category;

  const PromptIdea({
    required this.title,
    required this.prompt,
    required this.emoji,
    required this.category,
  });
}

const List<PromptIdea> homeTemplates = [
  PromptIdea(
    title: 'متجر منتجات منزلية',
    prompt: 'أريد متجرًا اسمه ركن البيت لبيع المنتجات المنزلية مع سلة شراء وتوصيل',
    emoji: '🛍️',
    category: AppCategory.store,
  ),
  PromptIdea(
    title: 'رفيق العادات',
    prompt: 'تطبيق لتتبّع العادات اليومية اسمه خطوة مع إحصائيات وتذكيرات',
    emoji: '🌿',
    category: AppCategory.health,
  ),
  PromptIdea(
    title: 'حجوزات عيادة',
    prompt: 'تطبيق لحجز مواعيد عيادتي اسمه موعدي مع تأكيد وتذكير',
    emoji: '📅',
    category: AppCategory.booking,
  ),
  PromptIdea(
    title: 'منصة كورسات',
    prompt: 'منصة كورسات اسمها مسار مع متابعة تقدّم المتعلمين',
    emoji: '🎓',
    category: AppCategory.education,
  ),
];

List<PromptIdea> promptIdeasFor(ExperienceLevel level) => switch (level) {
      ExperienceLevel.beginner => const [
          PromptIdea(
            title: 'متجر بسيط',
            prompt: 'أريد متجرًا بسيطًا لبيع المنتجات المنزلية اسمه ركن البيت',
            emoji: '🛍️',
            category: AppCategory.store,
          ),
          PromptIdea(
            title: 'تتبّع العادات',
            prompt: 'تطبيق لتتبّع عاداتي اليومية اسمه خطوة مع تذكيرات',
            emoji: '🌿',
            category: AppCategory.health,
          ),
          PromptIdea(
            title: 'حجز مواعيد',
            prompt: 'تطبيق لحجز مواعيد عيادتي اسمه موعدي',
            emoji: '📅',
            category: AppCategory.booking,
          ),
          PromptIdea(
            title: 'تنظيم المهام',
            prompt: 'تطبيق لتنظيم مهامي اليومية اسمه إنجاز',
            emoji: '✅',
            category: AppCategory.other,
          ),
        ],
      ExperienceLevel.designer => const [
          PromptIdea(
            title: 'متجر أزياء',
            prompt: 'متجر أزياء محلي بهوية بصرية جريئة اسمه أناقة',
            emoji: '👗',
            category: AppCategory.store,
          ),
          PromptIdea(
            title: 'تطبيق لياقة',
            prompt: 'تطبيق لياقة بتجربة استخدام أنيقة اسمه نشاط',
            emoji: '🏃',
            category: AppCategory.health,
          ),
          PromptIdea(
            title: 'منصة تعلّم',
            prompt: 'منصة كورسات بتصميم هادئ اسمه مسار',
            emoji: '🎓',
            category: AppCategory.education,
          ),
          PromptIdea(
            title: 'حجوزات صالون',
            prompt: 'تطبيق حجوزات صالون بلمسة فاخرة اسمه لمسة',
            emoji: '✨',
            category: AppCategory.booking,
          ),
        ],
      ExperienceLevel.developer => const [
          PromptIdea(
            title: 'منصة كورسات',
            prompt: 'منصة كورسات اسمه مسار مع لوحة تحكم للمدربين',
            emoji: '🎓',
            category: AppCategory.education,
          ),
          PromptIdea(
            title: 'متجر إلكتروني',
            prompt: 'متجر إلكتروني اسمه سوقنا مع إدارة مخزون وطلبات',
            emoji: '🛒',
            category: AppCategory.store,
          ),
          PromptIdea(
            title: 'تطبيق مالي',
            prompt: 'تطبيق مالي لتتبّع المصاريف مع تقارير اسمه رصيد',
            emoji: '📊',
            category: AppCategory.finance,
          ),
          PromptIdea(
            title: 'نظام حجوزات',
            prompt: 'نظام حجوزات متعدد الفروع اسمه حجز برو',
            emoji: '🗓️',
            category: AppCategory.booking,
          ),
        ],
      ExperienceLevel.business => const [
          PromptIdea(
            title: 'متجر قهوة',
            prompt: 'متجر لبيع القهوة المختصة مع توصيل اسمه قهوتي',
            emoji: '☕',
            category: AppCategory.store,
          ),
          PromptIdea(
            title: 'حجوزات الصالون',
            prompt: 'تطبيق حجوزات لصالوني مع تذكير العملاء اسمه موعدي',
            emoji: '💈',
            category: AppCategory.booking,
          ),
          PromptIdea(
            title: 'متجر المخبز',
            prompt: 'متجر إلكتروني لمخبز الحي اسمه مخبزنا مع الطلبات',
            emoji: '🥖',
            category: AppCategory.store,
          ),
          PromptIdea(
            title: 'مصاريف المشروع',
            prompt: 'تطبيق لتتبّع مصاريف المشروع الصغير مع تقارير اسمه دفتر',
            emoji: '🧾',
            category: AppCategory.finance,
          ),
        ],
    };
