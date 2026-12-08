import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'lesson_details_screen.dart';

class LessonsScreen extends StatelessWidget {
  const LessonsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('lessons'))),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: s.lessons.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final l = s.lessons[i];
          final done = s.completed.contains(l.number);
          final best = s.bestScorePercent(l.number);
          return AppCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => LessonDetailsScreen(number: l.number)),
            ),
            child: Row(children: [
              CircleAvatar(
                backgroundColor: done ? AppColors.ok : AppColors.navy,
                foregroundColor: Colors.white,
                child: done ? const Icon(Icons.check) : Text('${l.number}'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(s.lang == 'ar' ? l.titleAr : l.titleAm,
                      maxLines: 2, overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  if (s.lang != 'ar')
                    ArabicText(l.titleAr, size: 15, align: TextAlign.start,
                        color: Theme.of(context).colorScheme.onSurface.withAlpha(170)),
                  if (best != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text('${context.tr('best_score')}: $best%',
                          style: const TextStyle(fontSize: 12, color: AppColors.blue)),
                    ),
                ]),
              ),
              const Icon(Icons.chevron_right),
            ]),
          );
        },
      ),
    );
  }
}
