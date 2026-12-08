import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'lesson_details_screen.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  String _date(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final pct = (s.progress * 100).round();
    final recent = s.results.take(15).toList();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('nav_progress'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(children: [
              Text('$pct%', style: const TextStyle(fontSize: 44, fontWeight: FontWeight.bold, color: AppColors.blue)),
              Text('${s.done} / ${s.total} ${context.tr('completed_lessons')}'),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: s.progress,
                  minHeight: 12,
                  color: AppColors.gold,
                  backgroundColor: AppColors.blue.withAlpha(40),
                ),
              ),
            ]),
          ),
          SectionTitle(context.tr('lessons')),
          for (final l in s.lessons)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => LessonDetailsScreen(number: l.number)),
                ),
                child: Row(children: [
                  Icon(s.completed.contains(l.number) ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: s.completed.contains(l.number) ? AppColors.ok : Colors.grey),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text('${l.number}. ${s.lang == 'ar' ? l.titleAr : l.titleAm}',
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  Text(s.bestScorePercent(l.number) == null ? '—' : '${s.bestScorePercent(l.number)}%',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.blue)),
                ]),
              ),
            ),
          SectionTitle(context.tr('quiz_history')),
          if (recent.isEmpty)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text(context.tr('no_quizzes'), textAlign: TextAlign.center),
            ),
          for (final r in recent)
            ListTile(
              dense: true,
              leading: const Icon(Icons.quiz_outlined),
              title: Text(r.lessonNumber == null
                  ? context.tr('final_assessment')
                  : '${context.tr('lesson')} ${r.lessonNumber}'),
              subtitle: Text(_date(r.takenAt)),
              trailing: Text('${r.score}/${r.total}  (${(r.percent * 100).round()}%)',
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }
}
