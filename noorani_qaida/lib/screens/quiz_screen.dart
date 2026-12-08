import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../models/quiz.dart';
import '../services/quiz_generator.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'quiz_results_screen.dart';

/// Used for lesson quizzes, the final assessment and free practice
/// (practice = config.save == false: instant feedback, nothing stored).
class QuizScreen extends StatefulWidget {
  final QuizConfig config;
  const QuizScreen({super.key, required this.config});
  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  late List<Question> _questions;
  int _index = 0;
  int _score = 0;
  int? _selected;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final lang = context.read<AppState>().lang;
    _questions = QuizGenerator(lang).generate(widget.config.kinds, widget.config.count);
  }

  Question get _q => _questions[_index];

  String _prompt(BuildContext context, Question q) =>
      context.tr(q.promptKey).replaceAll('{x}', q.promptArg);

  void _select(int i) {
    if (_selected != null) return;
    setState(() {
      _selected = i;
      if (i == _q.answer) _score++;
    });
  }

  Future<void> _next() async {
    if (_busy) return;
    if (_index + 1 < _questions.length) {
      setState(() {
        _index++;
        _selected = null;
      });
      return;
    }
    setState(() => _busy = true);
    final nav = Navigator.of(context);
    final state = context.read<AppState>();
    try {
      if (widget.config.save) {
        await state.saveResult(widget.config.lessonNumber, _score, _questions.length);
      }
    } catch (e) {
      if (mounted) showMessage(context, '${context.tr('error')}: $e');
    }
    if (!mounted) return;
    nav.pushReplacement(MaterialPageRoute(
      builder: (_) => QuizResultsScreen(config: widget.config, score: _score, total: _questions.length),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final cfg = widget.config;
    final title = context.tr(cfg.titleKey).replaceAll('{x}', cfg.titleArg);
    if (_questions.isEmpty) {
      return Scaffold(appBar: AppBar(title: Text(title)), body: Center(child: Text(context.tr('not_found'))));
    }
    final q = _q;
    final cs = Theme.of(context).colorScheme;
    final answered = _selected != null;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            Row(children: [
              Text('${_index + 1} / ${_questions.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 12),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: (_index + (answered ? 1 : 0)) / _questions.length,
                    minHeight: 8,
                    color: AppColors.gold,
                    backgroundColor: AppColors.blue.withAlpha(40),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(children: [
                AppCard(
                  child: Column(children: [
                    Text(_prompt(context, q),
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                    if (q.big != null) ...[
                      const SizedBox(height: 8),
                      ArabicText(q.big!, size: 72, color: cs.primary),
                    ],
                  ]),
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < q.options.length; i++) ...[
                  _OptionTile(
                    text: q.options[i],
                    arabic: q.arabicOptions,
                    state: !answered
                        ? _OptState.idle
                        : i == q.answer
                            ? _OptState.correct
                            : i == _selected
                                ? _OptState.wrong
                                : _OptState.idle,
                    onTap: () => _select(i),
                  ),
                  const SizedBox(height: 10),
                ],
                if (answered)
                  AppCard(
                    color: (_selected == q.answer ? AppColors.ok : AppColors.bad).withAlpha(28),
                    child: Row(children: [
                      Icon(_selected == q.answer ? Icons.check_circle : Icons.cancel,
                          color: _selected == q.answer ? AppColors.ok : AppColors.bad),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '${context.tr(_selected == q.answer ? 'correct' : 'incorrect')}\n${q.explanation}',
                            style: const TextStyle(fontSize: 15),
                          ),
                        ),
                      ),
                    ]),
                  ),
              ]),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: answered && !_busy ? _next : null,
              child: Text(context.tr(_index + 1 == _questions.length ? 'finish' : 'next')),
            ),
          ]),
        ),
      ),
    );
  }
}

enum _OptState { idle, correct, wrong }

class _OptionTile extends StatelessWidget {
  final String text;
  final bool arabic;
  final _OptState state;
  final VoidCallback onTap;
  const _OptionTile({required this.text, required this.arabic, required this.state, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = state == _OptState.correct
        ? AppColors.ok
        : state == _OptState.wrong
            ? AppColors.bad
            : null;
    return AppCard(
      onTap: onTap,
      color: color?.withAlpha(36),
      padding: EdgeInsets.symmetric(vertical: arabic ? 6 : 16, horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        child: arabic
            ? ArabicText(text, size: 40, color: color)
            : Text(text,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: color)),
      ),
    );
  }
}
