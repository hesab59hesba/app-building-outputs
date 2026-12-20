import 'package:flutter/foundation.dart';

import 'models.dart';

class AppState extends ChangeNotifier {
  final List<MatchItem> matches = const [
    MatchItem(
      id: 'm1',
      league: 'الدوري المصري',
      homeTeam: 'الأهلي',
      awayTeam: 'الزمالك',
      status: MatchStatus.live,
      kickoff: 'اليوم · 20:00',
      venue: 'ستاد القاهرة الدولي',
      homeScore: 2,
      awayScore: 1,
      minute: 67,
    ),
    MatchItem(
      id: 'm2',
      league: 'الدوري الإسباني',
      homeTeam: 'ريال مدريد',
      awayTeam: 'برشلونة',
      status: MatchStatus.live,
      kickoff: 'اليوم · 21:00',
      venue: 'سانتياغو برنابيو',
      homeScore: 1,
      awayScore: 1,
      minute: 54,
    ),
    MatchItem(
      id: 'm3',
      league: 'الدوري الإنجليزي',
      homeTeam: 'مانشستر سيتي',
      awayTeam: 'ليفربول',
      status: MatchStatus.upcoming,
      kickoff: 'اليوم · 22:00',
      venue: 'الاتحاد',
    ),
    MatchItem(
      id: 'm4',
      league: 'دوري روشن',
      homeTeam: 'الهلال',
      awayTeam: 'النصر',
      status: MatchStatus.upcoming,
      kickoff: 'اليوم · 22:00',
      venue: 'المملكة أرينا',
    ),
    MatchItem(
      id: 'm5',
      league: 'الدوري الألماني',
      homeTeam: 'بايرن ميونخ',
      awayTeam: 'دورتموند',
      status: MatchStatus.upcoming,
      kickoff: 'غدًا · 20:30',
      venue: 'أليانز أرينا',
    ),
    MatchItem(
      id: 'm6',
      league: 'الدوري الفرنسي',
      homeTeam: 'باريس سان جيرمان',
      awayTeam: 'مارسيليا',
      status: MatchStatus.upcoming,
      kickoff: 'غدًا · 22:00',
      venue: 'حديقة الأمراء',
    ),
  ];

  final List<NewsArticle> news = const [
    NewsArticle(
      id: 'n1',
      category: 'الدوري المصري',
      title: 'الأهلي يحسم القمة بهدف متأخر',
      summary: 'هدف في الدقائق الأخيرة يمنح الأهلي نقاط المباراة كاملة.',
      body:
          'حسم الأهلي قمة الدوري المصري بهدف متأخر، بعد مباراة متكافئة شهدت تبادلًا للسيطرة في منتصف الملعب.\n\n'
          'جاء الهدف من هجمة مرتدة سريعة أنهت تمريرة بينية دفاع الزمالك، ليرتفع الفارق إلى ثلاث نقاط في صدارة الترتيب.\n\n'
          'ويلتقي الفريقان مجددًا بعد أسبوعين في مواجهة قد تحدد ملامح المنافسة على اللقب هذا الموسم.',
      source: 'الرياضة اليوم',
      timeAgo: 'قبل 25 دقيقة',
    ),
    NewsArticle(
      id: 'n2',
      category: 'الدوري الإسباني',
      title: 'ريال مدريد يستعيد نجمه قبل الكلاسيكو',
      summary: 'عودة اللاعب إلى التدريبات الجماعية تمنح المدرب خيارات أوسع.',
      body:
          'شارك نجم ريال مدريد في التدريبات الجماعية بعد تعافيه من إصابة في العضلة الخلفية أبعدته عن الملاعب لأسبوعين.\n\n'
          'ومن المتوقع أن يدخل ضمن قائمة الفريق لمواجهة برشلونة، بينما يفضل الجهاز الفني تجهيزه تدريجيًا.\n\n'
          'وتتجه الأنظار إلى وسط الملعب حيث يعتمد الفريقان على الضغط العالي واستعادة الكرة سريعًا.',
      source: 'كورة',
      timeAgo: 'قبل ساعة',
    ),
    NewsArticle(
      id: 'n3',
      category: 'الدوري الإنجليزي',
      title: 'مانشستر سيتي ينهي تحضيراته لمواجهة ليفربول',
      summary: 'تدريبات ختامية مركزة على الكرات الثابتة والتحولات السريعة.',
      body:
          'أنهى مانشستر سيتي تحضيراته لمواجهة ليفربول في قمة الجولة، بجلسة تدريبية ركزت على الكرات الثابتة.\n\n'
          'ويرغب المدرب في تقليل المساحات خلف الظهيرين أمام سرعة هجمات ليفربول المرتدة.\n\n'
          'الفائز بالمباراة يقترب خطوة كبيرة من صدارة الدوري الإنجليزي في منتصف الموسم.',
      source: 'مباريات',
      timeAgo: 'قبل ساعتين',
    ),
    NewsArticle(
      id: 'n4',
      category: 'دوري روشن',
      title: 'الهلال يكمل استعداداته لديربي الرياض',
      summary: 'الجهاز الفني يختار التشكيلة الأقرب لمواجهة النصر.',
      body:
          'اختتم الهلال تدريباته استعدادًا لديربي الرياض المنتظر، وسط منافسة قوية على مراكز وسط الملعب.\n\n'
          'وأكد المدرب أن الفريق جاهز بدنيًا ونفسيًا، وأن التشكيلة ستعتمد على التوازن بين الخبرة والسرعة.\n\n'
          'وتعد المواجهة فرصة للفريقين للاقتراب من قمة جدول دوري روشن.',
      source: 'الرياضة اليوم',
      timeAgo: 'قبل 3 ساعات',
    ),
    NewsArticle(
      id: 'n5',
      category: 'الدوري الألماني',
      title: 'دورتموند يمدد عقد مدربه حتى 2028',
      summary: 'استقرار فني جديد بعد سلسلة نتائج إيجابية في الدوري.',
      body:
          'أعلن دورتموند تمديد عقد مدربه حتى عام 2028، بعد اتفاق الطرفين على استكمال المشروع الفني الحالي.\n\n'
          'ويقود المدرب الفريق إلى المركز الثاني في الدوري الألماني، مع أفضل سجل هجومي في النصف الأول من الموسم.\n\n'
          'ويهدف النادي إلى المنافسة على اللقب والعودة بقوة في دوري أبطال أوروبا.',
      source: 'مباريات',
      timeAgo: 'أمس',
    ),
  ];

  final Set<String> _favoriteMatchIds = <String>{};
  final Set<String> _favoriteNewsIds = <String>{};

  List<MatchItem> get liveMatches =>
      matches.where((match) => match.isLive).toList(growable: false);

  List<MatchItem> get upcomingMatches =>
      matches.where((match) => !match.isLive).toList(growable: false);

  List<MatchItem> get favoriteMatches => matches
      .where((match) => _favoriteMatchIds.contains(match.id))
      .toList(growable: false);

  List<NewsArticle> get favoriteNews => news
      .where((article) => _favoriteNewsIds.contains(article.id))
      .toList(growable: false);

  bool isMatchFavorite(String id) => _favoriteMatchIds.contains(id);

  bool isNewsFavorite(String id) => _favoriteNewsIds.contains(id);

  void toggleMatchFavorite(String id) {
    if (!_favoriteMatchIds.remove(id)) {
      _favoriteMatchIds.add(id);
    }
    notifyListeners();
  }

  void toggleNewsFavorite(String id) {
    if (!_favoriteNewsIds.remove(id)) {
      _favoriteNewsIds.add(id);
    }
    notifyListeners();
  }
}
