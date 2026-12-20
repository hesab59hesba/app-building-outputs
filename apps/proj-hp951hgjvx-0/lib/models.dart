enum MatchStatus { live, upcoming }

class MatchItem {
  const MatchItem({
    required this.id,
    required this.league,
    required this.homeTeam,
    required this.awayTeam,
    required this.status,
    required this.kickoff,
    required this.venue,
    this.homeScore,
    this.awayScore,
    this.minute,
  });

  final String id;
  final String league;
  final String homeTeam;
  final String awayTeam;
  final MatchStatus status;
  final String kickoff;
  final String venue;
  final int? homeScore;
  final int? awayScore;
  final int? minute;

  bool get isLive => status == MatchStatus.live;

  String get statusText =>
      isLive ? 'مباشر · الدقيقة $minute' : 'تبدأ $kickoff';
}

class NewsArticle {
  const NewsArticle({
    required this.id,
    required this.category,
    required this.title,
    required this.summary,
    required this.body,
    required this.source,
    required this.timeAgo,
  });

  final String id;
  final String category;
  final String title;
  final String summary;
  final String body;
  final String source;
  final String timeAgo;
}
