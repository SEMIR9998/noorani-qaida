import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../models/lesson.dart';
import '../models/quiz.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/islamic_pattern.dart';
import 'edit_lesson_screen.dart';
import 'quiz_screen.dart';

class LessonDetailsScreen extends StatefulWidget {
  final int number;
  const LessonDetailsScreen({super.key, required this.number});
  @override
  State<LessonDetailsScreen> createState() => _LessonDetailsScreenState();
}

class _LessonDetailsScreenState extends State<LessonDetailsScreen> {
  final PageController _pageCtrl = PageController(viewportFraction: 0.82);

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    // Remember where the student stopped.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AppState>().openLesson(widget.number);
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final lesson = s.lessonByNumber(widget.number);
    if (lesson == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(context.tr('not_found'))));
    }
    final done = s.completed.contains(lesson.number);
    final hasPrev = s.lessonByNumber(lesson.number - 1) != null;
    final hasNext = s.lessonByNumber(lesson.number + 1) != null;

    return Scaffold(
      appBar: AppBar(
        title: Text('${context.tr('lesson')} ${lesson.number}'),
        actions: [
          IconButton(
            tooltip: context.tr('edit'),
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => EditLessonScreen(lesson: lesson)),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PatternBackground(
            color: AppColors.navy,
            patternColor: Colors.white.withAlpha(22),
            radius: BorderRadius.circular(24),
            padding: const EdgeInsets.all(20),
            child: Column(children: [
              ArabicText(lesson.titleAr, size: 26, color: AppColors.gold, bold: true),
              if (s.lang != 'ar') ...[
                const SizedBox(height: 6),
                Text(lesson.titleAm,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
              ],
            ]),
          ),
          SectionTitle(context.tr('explanation')),
          AppCard(child: Text(lesson.descAm, style: const TextStyle(fontSize: 15, height: 1.6))),
          if (lesson.samples.isNotEmpty) ...[
            SectionTitle(context.tr('examples')),
            _SamplesGrid(samples: lesson.samples),
          ],
          if (lesson.pages.isNotEmpty) ...[
            SectionTitle(context.tr('book_pages')),
            SizedBox(
              height: 380,
              child: PageView.builder(
                controller: _pageCtrl,
                itemCount: lesson.pages.length,
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: GestureDetector(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => _PageViewer(pages: lesson.pages, initial: i)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: _PageImage(path: lesson.pages[i], fit: BoxFit.cover, alignment: Alignment.topCenter),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(context.tr('tap_to_zoom'),
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
            ),
          ],
          const SizedBox(height: 20),
          Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.fitness_center),
                label: Text(context.tr('practice_lesson')),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => QuizScreen(
                    config: QuizConfig(
                      lessonNumber: lesson.number,
                      kinds: lesson.quizKinds,
                      count: 10,
                      save: false,
                      titleKey: 'practice',
                    ),
                  ),
                )),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                icon: const Icon(Icons.quiz),
                label: Text(context.tr('take_quiz')),
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => QuizScreen(
                    config: QuizConfig(
                      lessonNumber: lesson.number,
                      kinds: lesson.quizKinds,
                      count: 8,
                      titleKey: 'quiz_lesson',
                      titleArg: '${lesson.number}',
                    ),
                  ),
                )),
              ),
            ),
          ]),
          const SizedBox(height: 10),
          FilledButton.icon(
            style: FilledButton.styleFrom(backgroundColor: done ? AppColors.ok : AppColors.gold, foregroundColor: done ? Colors.white : AppColors.navy),
            icon: Icon(done ? Icons.check_circle : Icons.check_circle_outline),
            label: Text(context.tr(done ? 'lesson_done' : 'mark_complete')),
            onPressed: () async {
              await context.read<AppState>().setCompleted(lesson.number, !done);
            },
          ),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(
              child: TextButton.icon(
                icon: const Icon(Icons.chevron_left),
                label: Text(context.tr('prev')),
                onPressed: hasPrev
                    ? () => Navigator.of(context).pushReplacement(MaterialPageRoute(
                        builder: (_) => LessonDetailsScreen(number: lesson.number - 1)))
                    : null,
              ),
            ),
            Expanded(
              child: TextButton.icon(
                icon: const Icon(Icons.chevron_right),
                label: Text(context.tr('next')),
                onPressed: hasNext
                    ? () => Navigator.of(context).pushReplacement(MaterialPageRoute(
                        builder: (_) => LessonDetailsScreen(number: lesson.number + 1)))
                    : null,
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

class _SamplesGrid extends StatelessWidget {
  final List<Sample> samples;
  const _SamplesGrid({required this.samples});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final e in samples)
          SizedBox(
            width: 104,
            child: AppCard(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
              child: Column(children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: ArabicText(e.ar, size: 34, color: Theme.of(context).colorScheme.primary),
                ),
                if (e.am.isNotEmpty)
                  Text(e.am, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11)),
              ]),
            ),
          ),
      ],
    );
  }
}

class _PageImage extends StatelessWidget {
  final String path;
  final BoxFit fit;
  final Alignment alignment;
  const _PageImage({required this.path, this.fit = BoxFit.contain, this.alignment = Alignment.center});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      path,
      fit: fit,
      alignment: alignment,
      errorBuilder: (_, __, ___) => Container(
        color: Theme.of(context).colorScheme.surface,
        alignment: Alignment.center,
        child: const Icon(Icons.image_not_supported_outlined, size: 40),
      ),
    );
  }
}

class _PageViewer extends StatelessWidget {
  final List<String> pages;
  final int initial;
  const _PageViewer({required this.pages, required this.initial});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, title: Text(context.tr('book_pages'))),
      body: PageView.builder(
        controller: PageController(initialPage: initial),
        itemCount: pages.length,
        itemBuilder: (_, i) => InteractiveViewer(
          minScale: 1,
          maxScale: 5,
          child: Center(child: _PageImage(path: pages[i])),
        ),
      ),
    );
  }
}
