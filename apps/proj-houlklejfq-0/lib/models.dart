enum NotificationType { like, comment, follow }

class User {
  const User({
    required this.id,
    required this.name,
    required this.handle,
    required this.bio,
    required this.avatar,
  });

  final String id;
  final String name;
  final String handle;
  final String bio;
  final String avatar;

  User copyWith({String? name, String? bio, String? avatar}) => User(
        id: id,
        name: name ?? this.name,
        handle: handle,
        bio: bio ?? this.bio,
        avatar: avatar ?? this.avatar,
      );

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as String,
        name: json['name'] as String,
        handle: json['handle'] as String,
        bio: json['bio'] as String? ?? '',
        avatar: json['avatar'] as String? ?? '🙂',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'handle': handle,
        'bio': bio,
        'avatar': avatar,
      };
}

class Post {
  const Post({
    required this.id,
    required this.authorId,
    required this.text,
    required this.createdAt,
    required this.likes,
  });

  final String id;
  final String authorId;
  final String text;
  final int createdAt; // milliseconds since epoch
  final Set<String> likes; // user ids

  factory Post.fromJson(Map<String, dynamic> json) => Post(
        id: json['id'] as String,
        authorId: json['authorId'] as String,
        text: json['text'] as String? ?? '',
        createdAt: json['createdAt'] as int? ?? 0,
        likes: ((json['likes'] as List<dynamic>?) ?? <dynamic>[])
            .map((e) => e as String)
            .toSet(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorId': authorId,
        'text': text,
        'createdAt': createdAt,
        'likes': likes.toList(),
      };
}

class Comment {
  const Comment({
    required this.id,
    required this.authorId,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final String authorId;
  final String text;
  final int createdAt;

  factory Comment.fromJson(Map<String, dynamic> json) => Comment(
        id: json['id'] as String,
        authorId: json['authorId'] as String,
        text: json['text'] as String? ?? '',
        createdAt: json['createdAt'] as int? ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorId': authorId,
        'text': text,
        'createdAt': createdAt,
      };
}

class AppNotification {
  AppNotification({
    required this.id,
    required this.type,
    required this.actorId,
    required this.postId,
    required this.createdAt,
    required this.read,
  });

  final String id;
  final NotificationType type;
  final String actorId;
  final String? postId;
  final int createdAt;
  bool read;

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as String,
        type: NotificationType.values.byName(json['type'] as String),
        actorId: json['actorId'] as String,
        postId: json['postId'] as String?,
        createdAt: json['createdAt'] as int? ?? 0,
        read: json['read'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'actorId': actorId,
        'postId': postId,
        'createdAt': createdAt,
        'read': read,
      };
}
