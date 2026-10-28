import 'package:flutter/material.dart';
import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_typography.dart';

class MatchesScreen extends StatelessWidget {
  const MatchesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundBase,
        surfaceTintColor: Colors.transparent,
        title: Text('Partite', style: AppTypography.title),
        centerTitle: true,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _mockMatches.length,
        itemBuilder: (context, i) => _MatchCard(match: _mockMatches[i]),
      ),
    );
  }
}

class _Match {
  final String home;
  final String away;
  final Color homeColor;
  final Color awayColor;
  final String score;
  final String date;
  final String competition;

  const _Match({
    required this.home,
    required this.away,
    required this.homeColor,
    required this.awayColor,
    required this.score,
    required this.date,
    required this.competition,
  });
}

const _mockMatches = [
  _Match(home: 'Milan', away: 'Inter', homeColor: Color(0xFFFB090B), awayColor: Color(0xFF010180), score: '2 - 1', date: '28 Ago 2026', competition: 'Serie A'),
  _Match(home: 'Roma', away: 'Lazio', homeColor: Color(0xFF8E1F2F), awayColor: Color(0xFF7DD7F1), score: '1 - 1', date: '29 Ago 2026', competition: 'Serie A'),
  _Match(home: 'Napoli', away: 'Juventus', homeColor: Color(0xFF12A0D6), awayColor: Color(0xFF000000), score: '0 - 0', date: '31 Ago 2026', competition: 'Serie A'),
];

class _MatchCard extends StatelessWidget {
  final _Match match;
  const _MatchCard({required this.match});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.backgroundSurface.withValues(alpha: AppOpacity.surface),
        border: Border.all(color: AppColors.borderSubtle),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(match.competition, style: AppTypography.caption),
          const SizedBox(height: 8),
          Row(
            children: [
              _TeamDot(color: match.homeColor),
              const SizedBox(width: 8),
              Expanded(child: Text(match.home, style: AppTypography.bodyStrong)),
              Text(match.score, style: AppTypography.headline.copyWith(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(child: Text(match.away, style: AppTypography.bodyStrong, textAlign: TextAlign.right)),
              const SizedBox(width: 8),
              _TeamDot(color: match.awayColor),
            ],
          ),
          const SizedBox(height: 8),
          Text(match.date, style: AppTypography.caption),
        ],
      ),
    );
  }
}

class _TeamDot extends StatelessWidget {
  final Color color;
  const _TeamDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
