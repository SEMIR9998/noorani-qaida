import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../models/lesson.dart';
import '../models/quiz.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/islamic_pattern.dart';
import 'alphabet_screen.dart';
import 'lesson_details_screen.dart';
import 'quiz_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _title(Lesson l, String lang) => lang == 'ar' ? l.titleAr : l.titleAm;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final cont = s.continueLesson;
    final daily = s.dailyRecommendation;
    final pct = (s.progress * 100).round();
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            PatternBackground(
              color: Colors.white,
              patternColor: AppColors.blue.withAlpha(30),
              radius: BorderRadius.circular(28),
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
              child: Column(children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 200, maxWidth: 200),
                  child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
                ),
                const SizedBox(height: 8),
                Text(context.tr('welcome'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.navy)),
                const SizedBox(height: 4),
                Text(context.tr('welcome_sub'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black54)),
              ]),
            ),
            const SizedBox(height: 16),
            Row(children: [
              StatTile(value: '${s.total}', label: context.tr('total_lessons'), icon: Icons.menu_book),
              const SizedBox(width: 10),
              StatTile(value: '${s.done}', label: context.tr('completed_lessons'), icon: Icons.check_circle),
              const SizedBox(width: 10),
              StatTile(value: '$pct%', label: context.tr('progress'), icon: Icons.trending_up),
            ]),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: s.progress,
                minHeight: 10,
                color: AppColors.gold,
                backgroundColor: AppColors.blue.withAlpha(40),
              ),
            ),
            const SizedBox(height: 16),
            if (cont != null)
              FilledButton.icon(
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text('${context.tr(s.done == 0 && s.lastLesson == null ? 'start_learning' : 'continue_learning')} · ${context.tr('lesson')} ${cont.number}'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => LessonDetailsScreen(number: cont.number)),
                ),
              ),
            if (daily != null) ...[
              SectionTitle(context.tr('daily_rec')),
              AppCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => LessonDetailsScreen(number: daily.number)),
                ),
                child: Row(children: [
                  CircleAvatar(
                    backgroundColor: AppColors.gold.withAlpha(60),
                    child: Text('${daily.number}', style: const TextStyle(color: AppColors.navy, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_title(daily, s.lang), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 2),
                      Text(context.tr(s.firstIncomplete == null ? 'daily_review' : 'daily_next'),
                          style: const TextStyle(fontSize: 12)),
                    ]),
                  ),
                  const Icon(Icons.chevron_right),
                ]),
              ),
            ],
            SectionTitle(context.tr('quick_access')),
            Row(children: [
              Expanded(
                child: AppCard(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AlphabetScreen())),
                  child: Column(children: [
                    const ArabicText('أ ب ت', size: 28, color: AppColors.blue),
                    Text(context.tr('alphabet'), textAlign: TextAlign.center),
                  ]),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppCard(
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => QuizScreen(
                      config: const QuizConfig(kinds: ['mixed'], count: 20, titleKey: 'final_assessment'),
                    ),
                  )),
                  child: Column(children: [
                    const SizedBox(height: 8),
                    const Icon(Icons.emoji_events, size: 36, color: AppColors.gold),
                    const SizedBox(height: 8),
                    Text(context.tr('final_assessment'), textAlign: TextAlign.center),
                  ]),
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
