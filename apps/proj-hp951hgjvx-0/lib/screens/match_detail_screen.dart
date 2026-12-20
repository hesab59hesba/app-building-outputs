import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models.dart';

class MatchDetailScreen extends StatelessWidget {
  const MatchDetailScreen({super.key, required this.state, required this.match});

  final AppState state;
  final MatchItem match;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(match.league)),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final favorite = state.isMatchFavorite(match.id);
          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              Text(
                match.isLive
                    ? 'مباشر الآن · الدقيقة ${match.minute}'
                    : 'لم تبدأ بعد',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: match.isLive
                      ? scheme.primary
                      : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 28),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      match.homeTeam,
                      style: theme.textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        if (match.isLive)
                          Text(
                            '${match.homeScore} - ${match.awayScore}',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          )
                        else
                          Text(
                            match.kickoff,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        const SizedBox(height: 6),
                        Text(
                          match.isLive ? 'النتيجة الحالية' : 'موعد الانطلاق',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Text(
                      match.awayTeam,
                      style: theme.textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              const Divider(),
              _InfoRow(
                icon: Icons.stadium_outlined,
                label: 'الملعب',
                value: match.venue,
              ),
              _InfoRow(
                icon: Icons.emoji_events_outlined,
                label: 'البطولة',
                value: match.league,
              ),
              _InfoRow(
                icon: Icons.schedule_outlined,
                label: 'التوقيت',
                value: match.kickoff,
              ),
              const Divider(),
              const SizedBox(height: 32),
              FilledButton.icon(
                onPressed: () => state.toggleMatchFavorite(match.id),
                icon: Icon(
                  favorite ? Icons.bookmark : Icons.bookmark_border,
                  size: 20,
                ),
                label: Text(
                  favorite ? 'إزالة من المفضلة' : 'حفظ في المفضلة',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(icon, size: 20, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
