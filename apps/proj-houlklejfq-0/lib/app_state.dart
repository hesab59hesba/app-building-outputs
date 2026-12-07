import 'package:flutter/material.dart';

import 'data_store.dart';
import 'models.dart';

/// Exposes the [AppState] to the whole widget tree and rebuilds
/// listeners whenever it changes.
class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({super.key, required AppState notifier, required super.child})
      : super(notifier: notifier);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppStateScope>()!.notifier!;
}

class AppState extends ChangeNotifier {
  AppState({DataStore? store}) : _store = store ?? LocalDataStore();

  final DataStore _store;

  final Map<String, User> users = {};
  final Map<String, Post> posts = {};
  final Map<String, List<Comment>> comments = {};
  final Map<String, Set<String>> follows = {}; // follower -> followees
  final List<AppNotification> notifications = [];
  String currentUserId = 'u1';

  User get currentUser => users[currentUserId]!;

  int get unreadCount =>
      notifications.fold(0, (n, item) => n + (item.read ? 0 : 1));

  List<Post> get feedPosts => _sortedPosts(posts.values);

  List<Post> postsBy(String userId) =>
      _sortedPosts(posts.values.where((p) => p.authorId == userId));

  static List<Post> _sortedPosts(Iterable<Post> source) =>
      source.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  bool isFollowing(String followerId, String followeeId) =>
      follows[followerId]?.contains(followeeId) ?? false;

  int followerCount(String userId) => follows.values
      .where((set) => set.contains(userId))
      .length;

  int followingCount(String userId) => follows[userId]?.length ?? 0;

  // ---------------- Actions ----------------

  void createPost(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final post = Post(
      id: _nextId('p'),
      authorId: currentUserId,
      text: trimmed,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      likes: <String>{},
    );
    posts[post.id] = post;
    comments[post.id] = <Comment>[];
    _save();
    notifyListeners();
  }

  void toggleLike(String postId) {
    final post = posts[postId];
    if (post == null) return;
    if (post.likes.contains(currentUserId)) {
      post.likes.remove(currentUserId);
    } else {
      post.likes.add(currentUserId);
      if (post.authorId != currentUserId) {
        _addNotification(NotificationType.like, postId: postId);
      }
    }
    _save();
    notifyListeners();
  }

  void addComment(String postId, String text) {
    final trimmed = text.trim();
    final post = posts[postId];
    if (trimmed.isEmpty || post == null) return;
    final list = comments.putIfAbsent(postId, () => <Comment>[]);
    list.add(Comment(
      id: _nextId('c'),
      authorId: currentUserId,
      text: trimmed,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    ));
    if (post.authorId != currentUserId) {
      _addNotification(NotificationType.comment, postId: postId);
    }
    _save();
    notifyListeners();
  }

  void toggleFollow(String userId) {
    if (userId == currentUserId) return;
    final set = follows.putIfAbsent(currentUserId, () => <String>{});
    if (set.contains(userId)) {
      set.remove(userId);
    } else {
      set.add(userId);
      _addNotification(NotificationType.follow, postId: null);
    }
    _save();
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (final n in notifications) {
      n.read = true;
    }
    _save();
    notifyListeners();
  }

  void updateProfile({required String name, required String bio, required String avatar}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    users[currentUserId] =
        users[currentUserId]!.copyWith(name: trimmed, bio: bio.trim(), avatar: avatar);
    _save();
    notifyListeners();
  }

  // ---------------- Internals ----------------

  int _counter = 0;
  String _nextId(String prefix) {
    _counter += 1;
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}-$_counter';
  }

  void _addNotification(NotificationType type, {required String? postId}) {
    notifications.insert(
      0,
      AppNotification(
        id: _nextId('n'),
        type: type,
        actorId: currentUserId,
        postId: postId,
        createdAt: DateTime.now().millisecondsSinceEpoch,
        read: false,
      ),
    );
  }

  Future<void> load() async {
    Map<String, dynamic>? data;
    try {
      data = await _store.load();
    } catch (_) {
      data = null;
    }
    if (data == null || !_restore(data)) _seed();
    notifyListeners();
  }

  bool _restore(Map<String, dynamic> data) {
    try {
      currentUserId = data['currentUserId'] as String? ?? 'u1';

      users.clear();
      for (final raw in (data['users'] as List<dynamic>? ?? <dynamic>[])) {
        final user = User.fromJson(Map<String, dynamic>.from(raw as Map));
        users[user.id] = user;
      }

      posts.clear();
      comments.clear();
      for (final raw in (data['posts'] as List<dynamic>? ?? <dynamic>[])) {
        final post = Post.fromJson(Map<String, dynamic>.from(raw as Map));
        posts[post.id] = post;
        comments[post.id] = <Comment>[];
      }

      for (final raw in (data['comments'] as List<dynamic>? ?? <dynamic>[])) {
        final entry = Map<String, dynamic>.from(raw as Map);
        final postId = entry['postId'] as String?;
        if (postId == null || !posts.containsKey(postId)) continue;
        comments[postId] = ((entry['items'] as List<dynamic>?) ?? <dynamic>[])
            .map((e) => Comment.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }

      follows.clear();
      for (final raw in (data['follows'] as List<dynamic>? ?? <dynamic>[])) {
        final entry = Map<String, dynamic>.from(raw as Map);
        final follower = entry['follower'] as String?;
        if (follower == null) continue;
        follows[follower] =
            ((entry['followees'] as List<dynamic>?) ?? <dynamic>[])
                .map((e) => e as String)
                .toSet();
      }

      notifications.clear();
      for (final raw in (data['notifications'] as List<dynamic>? ?? <dynamic>[])) {
        notifications
            .add(AppNotification.fromJson(Map<String, dynamic>.from(raw as Map)));
      }

      return users.containsKey(currentUserId) && users.length > 1;
    } catch (_) {
      return false;
    }
  }

  Future<void> _save() async {
    await _store.save({
      'version': 1,
      'currentUserId': currentUserId,
      'users': users.values.map((u) => u.toJson()).toList(),
      'posts': posts.values.map((p) => p.toJson()).toList(),
      'comments': comments.entries
          .map((e) => {
                'postId': e.key,
                'items': e.value.map((c) => c.toJson()).toList(),
              })
          .toList(),
      'follows': follows.entries
          .map((e) => {'follower': e.key, 'followees': e.value.toList()})
          .toList(),
      'notifications': notifications.map((n) => n.toJson()).toList(),
    });
  }

  void _seed() {
    final int now = DateTime.now().millisecondsSinceEpoch;
    const int h = 3600000;
    const int m = 60000;

    currentUserId = 'u1';

    users
      ..clear()
      ..addEntries([
        for (final u in const [
          User(id: 'u1', name: 'نور الحسني', handle: 'nour', bio: 'مصممة واجهات 🎨 | أحب القهوة والكود', avatar: '🌟'),
          User(id: 'u2', name: 'أحمد سامر', handle: 'ahmed.dev', bio: 'مطوّر تطبيقات موبايل', avatar: '🧑‍💻'),
          User(id: 'u3', name: 'ليلى مراد', handle: 'layla', bio: 'مصوّرة فوتوغرافية 📷', avatar: '🌸'),
          User(id: 'u4', name: 'يوسف عادل', handle: 'youssef', bio: 'شغوف بالتقنية والقراءة 📚', avatar: '🦉'),
          User(id: 'u5', name: 'مريم قاسم', handle: 'maryam', bio: 'كاتبة ومحبّة للشعر ✍️', avatar: '🕊️'),
          User(id: 'u6', name: 'خالد نجيب', handle: 'khaled', bio: 'رياضي ولا أعترف إلا بالمجهود 💪', avatar: '🏃'),
          User(id: 'u7', name: 'سارة فؤاد', handle: 'sara', bio: 'طبيبة أسنان 🦷', avatar: '🌼'),
          User(id: 'u8', name: 'عمر رياض', handle: 'omar', bio: 'رحّالة ✈️ أحصي الذكريات لا الدول', avatar: '🧭'),
        ])
          MapEntry(u.id, u)
      ]);

    void addPost(Post post, List<Comment> postComments) {
      posts[post.id] = post;
      comments[post.id] = postComments;
    }

    addPost(
      const Post(
        id: 'p0', authorId: 'u1',
        text: 'أخيرًا أنجزت تصميم التطبيق الجديد بعد أسبوعين من العمل! شاركوني آراءكم 🎨✨',
        createdAt: 0, likes: {'u2', 'u3', 'u7', 'u8'},
      ),
      [
        Comment(id: 'c01', authorId: 'u2', text: 'تصميم مذهل يا نور! تفاصيل رائعة 🔥', createdAt: 0),
        Comment(id: 'c02', authorId: 'u7', text: 'بالنجاح دائمًا 🌟', createdAt: 0),
      ],
    );
    addPost(
      const Post(
        id: 'p1', authorId: 'u2',
        text: 'أطلقت تحديثًا جديدًا لتطبيقي اليوم، أجمل ما في البرمجة أن ترى عملك يصل إلى الناس 🚀',
        createdAt: 0, likes: {'u1', 'u3', 'u5', 'u7'},
      ),
      [
        Comment(id: 'c03', authorId: 'u1', text: 'مبارك! بانتظار التجربة 👏', createdAt: 0),
        Comment(id: 'c04', authorId: 'u3', text: 'تصدّق دائمًا في نفسك 💜', createdAt: 0),
      ],
    );
    addPost(
      const Post(
        id: 'p2', authorId: 'u3',
        text: 'غروب اليوم كان استثنائيًا، التقطت هذه اللقطة قبيل المغيب مباشرة 🌅',
        createdAt: 0, likes: {'u1', 'u2', 'u4', 'u5', 'u6', 'u8'},
      ),
      [
        Comment(id: 'c05', authorId: 'u5', text: 'لقطة ساحرة! ما نوع الكاميرا؟ 📸', createdAt: 0),
        Comment(id: 'c06', authorId: 'u1', text: 'ألوان تحفة فنية 🌅', createdAt: 0),
      ],
    );
    addPost(
      const Post(
        id: 'p3', authorId: 'u5',
        text: '«وما الضيق إلا أن يتبعه فرج» … مساء الجميل والطمأنينة للجميع 🌙',
        createdAt: 0, likes: {'u2', 'u4', 'u7'},
      ),
      [],
    );
    addPost(
      const Post(
        id: 'p4', authorId: 'u6',
        text: '١٢ كيلومترًا هذا الصباح! من يرافقني في المسيرة غدًا؟ 🏃‍♂️',
        createdAt: 0, likes: {'u1', 'u2', 'u4'},
      ),
      [
        Comment(id: 'c07', authorId: 'u8', text: 'أنا معك، الساعة السادسة إذًا ⏰', createdAt: 0),
      ],
    );
    addPost(
      const Post(
        id: 'p5', authorId: 'u8',
        text: 'وصلت إلى إسطنبول، المدينة التي تجمع بين قارتين في نبضة واحدة ✈️',
        createdAt: 0, likes: {'u1', 'u3', 'u5', 'u7'},
      ),
      [],
    );
    addPost(
      const Post(
        id: 'p6', authorId: 'u7',
        text: 'تذكير صغير: ابتسامتك أول ما يراه الناس، فاعتنِ بها دائمًا 😁',
        createdAt: 0, likes: {'u2', 'u5', 'u6'},
      ),
      [
        Comment(id: 'c08', authorId: 'u2', text: 'تذكير مهم في وقته 😄', createdAt: 0),
      ],
    );
    addPost(
      const Post(
        id: 'p7', authorId: 'u4',
        text: 'أنهيت كتاب «العادات الذرية»، الخلاصة: التغييرات الصغيرة تتراكم إلى نتائج ضخمة 📖',
        createdAt: 0, likes: {'u1', 'u2', 'u3', 'u8'},
      ),
      [
        Comment(id: 'c09', authorId: 'u1', text: 'كتاب يغيّر القليل من عاداتك كثيرًا 👏', createdAt: 0),
      ],
    );

    // Give every seeded post its own relative timestamp.
    final ages = <String, int>{
      'p0': 2 * h, 'p1': 4 * h, 'p2': 7 * h, 'p3': 22 * h,
      'p4': 26 * h, 'p5': 30 * h, 'p6': 47 * h, 'p7': 50 * h,
    };
    for (final entry in ages.entries) {
      final post = posts[entry.key]!;
      posts[entry.key] = Post(
        id: post.id, authorId: post.authorId, text: post.text,
        createdAt: now - entry.value, likes: post.likes,
      );
    }

    void shiftComments(String postId, List<int> agesMinutes) {
      final list = comments[postId]!;
      comments[postId] = [
        for (var i = 0; i < list.length; i++)
          Comment(
            id: list[i].id, authorId: list[i].authorId, text: list[i].text,
            createdAt: now - agesMinutes[i] * m,
          ),
      ];
    }

    shiftComments('p0', [90, 60]);
    shiftComments('p1', [180, 150]);
    shiftComments('p2', [360, 300]);
    shiftComments('p4', [25 * 60]);
    shiftComments('p6', [45 * 60]);
    shiftComments('p7', [49 * 60]);

    follows
      ..clear()
      ..addAll({
        'u1': {'u2', 'u3', 'u5', 'u6', 'u8'},
        'u2': {'u1', 'u3', 'u4'},
        'u3': {'u1', 'u2', 'u5', 'u8'},
        'u4': {'u2', 'u6'},
        'u5': {'u1', 'u3', 'u8'},
        'u6': {'u4'},
        'u7': {'u1', 'u3', 'u5'},
        'u8': {'u1', 'u3'},
      });

    notifications
      ..clear()
      ..addAll([
        AppNotification(id: 'n1', type: NotificationType.like, actorId: 'u2', postId: 'p0', createdAt: now - 95 * m, read: false),
        AppNotification(id: 'n2', type: NotificationType.comment, actorId: 'u7', postId: 'p0', createdAt: now - 60 * m, read: false),
        AppNotification(id: 'n3', type: NotificationType.like, actorId: 'u3', postId: 'p0', createdAt: now - 40 * m, read: false),
        AppNotification(id: 'n4', type: NotificationType.follow, actorId: 'u5', postId: null, createdAt: now - 5 * h, read: true),
        AppNotification(id: 'n5', type: NotificationType.like, actorId: 'u8', postId: 'p0', createdAt: now - 8 * h, read: true),
        AppNotification(id: 'n6', type: NotificationType.follow, actorId: 'u8', postId: null, createdAt: now - 26 * h, read: true),
      ]);
  }
}
