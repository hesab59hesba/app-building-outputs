import '../models/snippet.dart';

List<Snippet> buildSeedSnippets() {
  return const [
    Snippet(
      id: 's1',
      title: 'أول عنصر آمن في أي قائمة',
      summary:
          'بدل تكرار التحقق من الطول، أضف امتدادًا صغيرًا يعيد أول عنصر أو قيمة فارغة.',
      code: '''extension FirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
final user = users.firstOrNull;
if (user != null) {
  openProfile(user);
}''',
      language: CodeLanguage.dart,
      author: 'ليلى منصور',
      handle: '@layla.codes',
      timeLabel: 'منذ ساعتين',
      saves: 18,
      tags: ['Dart', 'Extensions'],
    ),
    Snippet(
      id: 's2',
      title: 'أوقف الطلبات المتكررة بهدوء',
      summary: 'دالة debounce صغيرة تحمي واجهة البحث من كل ضغطة حرف.',
      code: '''export function debounce(fn, delay = 250) {
  let timer;
  return (...args) => {
    clearTimeout(timer);
    timer = setTimeout(() => fn(...args), delay);
  };
}

const search = debounce(fetchResults, 300);''',
      language: CodeLanguage.javascript,
      author: 'يوسف حداد',
      handle: '@yousef.build',
      timeLabel: 'منذ ٤ ساعات',
      saves: 12,
      tags: ['JavaScript', 'UI'],
    ),
    Snippet(
      id: 's3',
      title: 'قسّم قائمة إلى دفعات نظيفة',
      summary:
          'مولّد بسيط يحافظ على استهلاك الذاكرة خفيفًا عند معالجة البيانات الكبيرة.',
      code: '''def chunks(items, size):
    for start in range(0, len(items), size):
        yield items[start:start + size]

for batch in chunks(rows, 100):
    save(batch)''',
      language: CodeLanguage.python,
      author: 'مريم العتيبي',
      handle: '@maryam.py',
      timeLabel: 'أمس',
      saves: 9,
      tags: ['Python', 'Data'],
    ),
    Snippet(
      id: 's4',
      title: 'آخر طلب لكل مستخدم',
      summary:
          'نافذة ترتيب واحدة تغنيك عن استعلام منفصل لكل مستخدم داخل التقرير.',
      code: '''WITH ranked AS (
  SELECT
    user_id,
    created_at,
    ROW_NUMBER() OVER (
      PARTITION BY user_id
      ORDER BY created_at DESC
    ) AS rn
  FROM orders
)
SELECT * FROM ranked WHERE rn = 1;''',
      language: CodeLanguage.sql,
      author: 'سامي القحطاني',
      handle: '@sami.data',
      timeLabel: 'منذ يومين',
      saves: 21,
      tags: ['SQL', 'Window Functions'],
    ),
    Snippet(
      id: 's5',
      title: 'اجعل الخطأ جزءًا من النوع',
      summary:
          'نتيجة صريحة تجبرك على التعامل مع الحالتين قبل أن يشتكي المستخدم.',
      code: '''type Result<T> =
  | { ok: true; value: T }
  | { ok: false; error: string };

function parseAge(input: string): Result<number> {
  const value = Number(input);
  return Number.isFinite(value)
    ? { ok: true, value }
    : { ok: false, error: "Invalid age" };
}''',
      language: CodeLanguage.typescript,
      author: 'نورة الشمري',
      handle: '@noura.types',
      timeLabel: 'منذ ٣ أيام',
      saves: 15,
      tags: ['TypeScript', 'Types'],
    ),
    Snippet(
      id: 's6',
      title: 'ادمج مصدرين دون انتظار متسلسل',
      summary:
          'شغّل الطلبين معًا ثم اجمع النتائج، مع إبقاء الخطأ الأول ظاهرًا بوضوح.',
      code: '''Future<List<User>> loadUsers() async {
  final batches = await Future.wait([
    fetchLocal(),
    fetchRemote(),
  ], eagerError: false);

  return batches.expand((items) => items).toList();
}''',
      language: CodeLanguage.dart,
      author: 'عمر خالد',
      handle: '@omar.dev',
      timeLabel: 'منذ ٣ أيام',
      saves: 7,
      tags: ['Dart', 'Async'],
    ),
    Snippet(
      id: 's7',
      title: 'انسخ الحالة قبل تعديلها',
      summary: 'نسخة عميقة بسطر واحد تحميك من تعديلات تنتقل إلى الشاشة الأخرى.',
      code: '''const snapshot = structuredClone(state);

snapshot.filters.active = true;
state.filters.active = false;

render(state, snapshot);''',
      language: CodeLanguage.javascript,
      author: 'هدى سالم',
      handle: '@huda.js',
      timeLabel: 'منذ ٤ أيام',
      saves: 11,
      tags: ['JavaScript', 'State'],
    ),
    Snippet(
      id: 's8',
      title: 'قِس زمن أي كتلة بسطر واحد',
      summary:
          'مدير سياق صغير يطبع المدة عند الخروج حتى لو حدث خطأ داخل الكتلة.',
      code: '''from contextlib import contextmanager
import time

@contextmanager
def timed(label):
    start = time.perf_counter()
    try:
        yield
    finally:
        elapsed = time.perf_counter() - start
        print(f"{label}: {elapsed:.3f}s")

with timed("render"):
    build_report()''',
      language: CodeLanguage.python,
      author: 'ريم فارس',
      handle: '@reem.py',
      timeLabel: 'منذ ٥ أيام',
      saves: 6,
      tags: ['Python', 'Performance'],
    ),
  ];
}
