import '../models/reader_document.dart';
import 'sample_pdf_data.dart';

class SampleDocument {
  const SampleDocument({
    required this.id,
    required this.title,
    required this.author,
    required this.category,
    required this.glyph,
    required this.tone,
    required this.pages,
    required this.pdfBase64,
  });

  final String id;
  final String title;
  final String author;
  final String category;
  final String glyph;
  final CoverTone tone;
  final List<String> pages;
  final String pdfBase64;

  String get documentId => 'sample-$id';
}

String _page(List<String> paragraphs) => paragraphs.join('\n\n');

final List<SampleDocument> sampleCatalog = <SampleDocument>[
  SampleDocument(
    id: 'breathe',
    title: 'تنفّس بهدوء',
    author: 'فريق قارئي المريح',
    category: 'تطوير الذات',
    glyph: '🍃',
    tone: CoverTone.sage,
    pdfBase64: sampleBreathePdfBase64,
    pages: <String>[
      _page(<String>[
        'تنفّس بهدوء',
        'دليل قصير لتهدئة العقل في خمس دقائق',
        'ليس عليك أن تصل إلى كل شيء اليوم. أحياناً تكون الخطوة الأولى مجرد نفس عميق، ومساحة صغيرة تصنعها لنفسك بعيداً عن الضجيج.',
        'الخطوة الأولى: توقّف',
        'اجلس في مكان هادئ، وأرخِ كتفيك، ثم تنفّس ببطء. لا تحاول إيقاف الأفكار، دعها تمر مثل سحابة في سماء واسعة، ثم عد إلى اللحظة الحالية.',
      ]),
      _page(<String>[
        'الخطوة الثانية: لاحظ',
        'خذ شهيقاً عميقاً من أنفك، واحسب إلى أربعة، ثم أخرجه بهدوء من فمك واحسب إلى ستة. كرّر ذلك خمس مرات، ولا تقلق إن شتت ذهنك، فمجرد ملاحظتك لذلك تعني أنك تعود.',
        'انظر حولك وسمِّ ثلاث أشياء تراها، وشيئين تسمعهما، وشيئاً واحداً تلمسه. هذا التمرين الصغير يعيد عقلك إلى جسدك بلطف.',
        'الخطوة الثالثة: اختر',
        'بعد أن تهدأ، اسأل نفسك سؤالاً واحداً: ما أصغر خطوة يمكنني إنجازها الآن؟ اكتبها في سطر واحد، ثم ابدأ بها دون أن تنتظر الشعور المثالي.',
      ]),
      _page(<String>[
        'عندما يضيق الوقت',
        'لا تحتاج إلى خمس دقائق كاملة. ثلاث أنفاس واعية تكفي لتغيير نبرة يومك، ويمكنك أن تأخذها قبل مكالمة مهمة أو بعد يوم طويل.',
        'تذكّر أن الهدوء ليس غياب الضجيج، بل طريقتك في البقاء معه. كلما تدرّبت على العودة إلى نفسك، صار ذلك أسهل وأقرب.',
        'اقرأ هذه الصفحة مرة أخرى ببطء، ثم أغلق عينيك لثلاثين ثانية. أنت تفعل ما يكفي.',
      ]),
    ],
  ),
  SampleDocument(
    id: 'slow_reading',
    title: 'فن القراءة البطيئة',
    author: 'فريق قارئي المريح',
    category: 'قراءة',
    glyph: '📖',
    tone: CoverTone.sky,
    pdfBase64: sampleSlowReadingPdfBase64,
    pages: <String>[
      _page(<String>[
        'فن القراءة البطيئة',
        'كيف نقرأ أقل ونفهم أكثر',
        'ليست القراءة سباقاً نحو عدد الصفحات. الكتاب الجيد يشبه صديقاً هادئاً، لا نستعجل حديثه، بل نمنحه وقتاً كي يصل معناه.',
        'اقرأ أقل، وتعمّق أكثر',
        'اختر كتاباً واحداً والتزم به حتى نهايته. بدلاً من أن تمرّ على عشرين صفحة في جلسة واحدة، توقّف عند فكرة واحدة وأعد قراءتها، ثم اكتب سؤالاً واحداً عنها.',
        'المفكرة الصغيرة تغيّر الكثير. حين تكتب ما فهمته بكلماتك، يتحول الكلام المطبوع إلى معرفة تسكن فيك.',
      ]),
      _page(<String>[
        'دع الكتاب يتنفس',
        'خصص لكل جلسة عشرين دقيقة بلا هاتف. اجلس في مكان تحبه، واشرب شيئاً دافئاً، وابدأ بصفحات قليلة. الهدف ليس إنهاء الفصل، بل أن تبقى حاضراً.',
        'ثلاث علامات بسيطة',
        'ضع خطاً تحت الجملة التي توقفك، ونجمة عند الفكرة التي تفاجئك، ودائرة حول الكلمة التي تريد العودة إليها لاحقاً. لا تبالغ، فعلامتان أو ثلاث في الصفحة تكفي.',
        'بعد أن تغلق الكتاب، خذ نفساً واذكر فكرة واحدة فقط. هذه الفكرة هي حصيلة جلستك، وهي التي ستبقى معك بعد أسبوع.',
      ]),
      _page(<String>[
        'القراءة كعادة يومية',
        'اربط القراءة بعادة تحبها: فنجان قهوة صباحي، أو جلوس قرب النافذة قبل النوم. حين تصبح القراءة جزءاً من طقس جميل، لن تحتاج إلى القوة كي تبدأ.',
        'عشرة أيام من عشر دقائق أفضل من يوم واحد طويل، ثم انقطاع طويل. ابدأ صغيراً، وكن لطيفاً مع نفسك حين تغيب، ثم عد من جديد.',
        'وأخيراً، لا تقرأ كي تنهي. اقرأ كي تفهم، ولتترك في داخلك أثراً هادئاً يستمر بعد أن تغلق الصفحة الأخيرة.',
      ]),
    ],
  ),
  SampleDocument(
    id: 'letter',
    title: 'رسالة إلى نفسي',
    author: 'فريق قارئي المريح',
    category: 'خواطر',
    glyph: '💌',
    tone: CoverTone.rose,
    pdfBase64: sampleLetterPdfBase64,
    pages: <String>[
      _page(<String>[
        'رسالة إلى نفسي',
        'خواطر قصيرة عن الهدوء والامتنان',
        'يا نفسي، توقفي لحظة. أنتِ تفعلين أكثر مما تظنين، وتتحملين أكثر مما تقولين. امنحي نفسك اليوم عذراً صغيراً، وابتسمي دون سبب.',
        'الأشياء الصغيرة تستحق أن تُرى: ضوء الصباح على الحائط، صوت المطر الخفيف، فنجان يشبه يديك، ورسالة من صديق قديم.',
      ]),
      _page(<String>[
        'اشكري بهدوء',
        'الحمد لله على يوم لم يكتمل بعد، وعلى فرصٍ لم نعرف كيف نصل إليها. اكتبي ثلاث نعم عشتها اليوم، ولا تستهيني بأصغرها.',
        'واحتفظي في قلبك بمساحة للغد. لا تحمليه كل شيء اليوم، فلكل يومٍ سعيه، ولكل خطوة وقتها.',
        'وحين تشعرين بالتعب، عودي إلى هذه السطور واقرئيها كأنها من صديقة تحبك. أنتِ تستحقين الهدوء، وتستحقين أن تبدأي من جديد.',
      ]),
    ],
  ),
];

SampleDocument sampleById(String id) {
  return sampleCatalog.firstWhere((sample) => sample.id == id);
}

ReaderDocument documentFromSample(
  SampleDocument sample, {
  required DateTime now,
  int currentPage = 0,
  bool isCompleted = false,
  Set<int> bookmarkedPages = const <int>{},
  DateTime? addedAt,
  DateTime? lastOpenedAt,
}) {
  return ReaderDocument(
    id: sample.documentId,
    title: sample.title,
    author: sample.author,
    category: sample.category,
    pages: sample.pages,
    addedAt: addedAt ?? now,
    lastOpenedAt: lastOpenedAt ?? now,
    currentPage: currentPage,
    isCompleted: isCompleted,
    bookmarkedPages: bookmarkedPages,
    glyph: sample.glyph,
    tone: sample.tone,
  );
}

List<ReaderDocument> initialLibrary(DateTime now) {
  final breathe = sampleById('breathe');
  final letter = sampleById('letter');
  return <ReaderDocument>[
    documentFromSample(
      breathe,
      now: now,
      currentPage: 1,
      bookmarkedPages: const <int>{0},
      addedAt: now.subtract(const Duration(days: 3, hours: 2)),
      lastOpenedAt: now.subtract(const Duration(hours: 2)),
    ),
    documentFromSample(
      letter,
      now: now,
      currentPage: 1,
      isCompleted: true,
      addedAt: now.subtract(const Duration(days: 6, hours: 4)),
      lastOpenedAt: now.subtract(const Duration(days: 1, hours: 3)),
    ),
  ];
}

CoverTone toneForTitle(String title) {
  final hash = title.codeUnits.fold<int>(0, (sum, unit) => sum + unit);
  const tones = <CoverTone>[
    CoverTone.sage,
    CoverTone.amber,
    CoverTone.rose,
    CoverTone.sky,
    CoverTone.lilac,
  ];
  return tones[hash % tones.length];
}

ReaderDocument documentFromExtractedPdf({
  required String id,
  required String title,
  required List<String> pages,
  required String author,
  required String category,
  required String glyph,
  required CoverTone tone,
  required DateTime now,
}) {
  return ReaderDocument(
    id: id,
    title: title,
    author: author,
    category: category,
    pages: pages,
    addedAt: now,
    lastOpenedAt: now,
    glyph: glyph,
    tone: tone,
  );
}
