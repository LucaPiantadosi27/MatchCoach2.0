import 'package:flutter/material.dart';
import '../../design_system/tokens/app_colors.dart';
import '../../design_system/tokens/app_typography.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundBase,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundBase,
        surfaceTintColor: Colors.transparent,
        title: Text('Calendario', style: AppTypography.title),
        centerTitle: true,
        elevation: 0,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _mockDays.length,
        itemBuilder: (context, i) => _DayCard(day: _mockDays[i]),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: AppColors.textOnBrand,
        onPressed: () {},
        child: const Icon(Icons.upload_file),
      ),
    );
  }
}

class _Day {
  final String date;
  final String weekday;
  final List<String> matches;

  const _Day({
    required this.date,
    required this.weekday,
    required this.matches,
  });
}

const _mockDays = [
  _Day(date: '28 Ago', weekday: 'Venerdì', matches: ['Milan vs Inter', 'Roma vs Lazio']),
  _Day(date: '29 Ago', weekday: 'Sabato', matches: ['Napoli vs Juventus']),
  _Day(date: '31 Ago', weekday: 'Lunedì', matches: ['Atalanta vs Fiorentina', 'Bologna vs Torino']),
];

class _DayCard extends StatelessWidget {
  final _Day day;
  const _DayCard({required this.day});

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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.brandTint,
              border: Border.all(color: AppColors.borderBrand),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(day.weekday.substring(0, 3).toUpperCase(), style: AppTypography.caption),
                Text(day.date, style: AppTypography.bodyStrong),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: day.matches
                  .map((m) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(m, style: AppTypography.body),
                      ))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
