import 'package:flutter/material.dart';

import '../app_state.dart';
import '../widgets/match_tile.dart';
import '../widgets/section_header.dart';

class MatchesScreen extends StatelessWidget {
  const MatchesScreen({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المباريات')),
      body: ListenableBuilder(
        listenable: state,
        builder: (context, _) {
          final live = state.liveMatches;
          final upcoming = state.upcomingMatches;
          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              SectionHeader(
                title: 'مباشر الآن',
                showLiveDot: true,
                trailing: live.isEmpty ? null : '${live.length}',
              ),
              if (live.isEmpty)
                const EmptyNote('لا توجد مباريات مباشرة الآن.')
              else
                ...live.map((match) => MatchTile(state: state, match: match)),
              const SizedBox(height: 20),
              SectionHeader(
                title: 'القادمة',
                trailing: upcoming.isEmpty ? null : '${upcoming.length}',
              ),
              if (upcoming.isEmpty)
                const EmptyNote('لا توجد مباريات قادمة حاليًا.')
              else
                ...upcoming.map(
                  (match) => MatchTile(state: state, match: match),
                ),
            ],
          );
        },
      ),
    );
  }
}
