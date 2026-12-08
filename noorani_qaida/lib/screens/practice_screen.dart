import 'dart:math';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/arabic_data.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../models/quiz.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'quiz_screen.dart';

class PracticeScreen extends StatelessWidget {
  const PracticeScreen({super.key});

  void _quiz(BuildContext context, String titleKey, List<String> kinds) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => QuizScreen(
        config: QuizConfig(kinds: kinds, count: 10, save: false, titleKey: titleKey),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final items = <_Item>[
      _Item(Icons.abc, 'pr_letters', 'pr_letters_d', () => _quiz(context, 'pr_letters', ['letters'])),
      _Item(Icons.format_shapes, 'pr_harakat', 'pr_harakat_d', () => _quiz(context, 'pr_harakat', ['harakat', 'tanween'])),
      _Item(Icons.link, 'pr_combos', 'pr_combos_d', () => _quiz(context, 'pr_combos', ['combos'])),
      _Item(Icons.swap_horiz, 'pr_madd', 'pr_madd_d', () => _quiz(context, 'pr_madd', ['madd'])),
      _Item(Icons.stop_circle_outlined, 'pr_sukoon', 'pr_sukoon_d', () => _quiz(context, 'pr_sukoon', ['sukoon', 'shadda'])),
      _Item(Icons.auto_stories, 'pr_reading', 'pr_reading_d',
          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ReadingPracticeScreen()))),
      _Item(Icons.extension, 'pr_match', 'pr_match_d',
          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MatchGameScreen()))),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('practice'))),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final it = items[i];
          return AppCard(
            onTap: it.onTap,
            child: Row(children: [
              CircleAvatar(
                backgroundColor: AppColors.blue.withAlpha(30),
                child: Icon(it.icon, color: AppColors.blue),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(context.tr(it.title), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text(context.tr(it.desc), style: const TextStyle(fontSize: 12)),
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

class _Item {
  final IconData icon;
  final String title;
  final String desc;
  final VoidCallback onTap;
  _Item(this.icon, this.title, this.desc, this.onTap);
}

/// Flash-card style reading practice with fully vocalised Quranic text.
class ReadingPracticeScreen extends StatefulWidget {
  const ReadingPracticeScreen({super.key});
  @override
  State<ReadingPracticeScreen> createState() => _ReadingPracticeScreenState();
}

class _ReadingPracticeScreenState extends State<ReadingPracticeScreen> {
  int _i = 0;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final items = s.reading;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('pr_reading'))),
      body: items.isEmpty
          ? Center(child: Text(context.tr('not_found')))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [
                Text('${_i + 1} / ${items.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Expanded(
                  child: AppCard(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: ArabicText(items[_i].text, size: 64, color: Theme.of(context).colorScheme.primary),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(context.tr('reading_hint'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.chevron_left),
                      label: Text(context.tr('prev')),
                      onPressed: _i > 0 ? () => setState(() => _i--) : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      icon: const Icon(Icons.chevron_right),
                      label: Text(context.tr('next')),
                      onPressed: _i + 1 < items.length ? () => setState(() => _i++) : null,
                    ),
                  ),
                ]),
              ]),
            ),
    );
  }
}

/// Memory/matching activity: connect each letter to its name.
class MatchGameScreen extends StatefulWidget {
  const MatchGameScreen({super.key});
  @override
  State<MatchGameScreen> createState() => _MatchGameScreenState();
}

class _MatchGameScreenState extends State<MatchGameScreen> {
  final _r = Random();
  late List<Letter> _letters;
  late List<Letter> _names;
  final Set<String> _matched = {};
  Letter? _selLetter;
  Letter? _selName;
  int _mistakes = 0;

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    final all = [...ArabicData.letters]..shuffle(_r);
    _letters = all.take(6).toList();
    _names = [..._letters]..shuffle(_r);
    _matched.clear();
    _selLetter = null;
    _selName = null;
    _mistakes = 0;
  }

  void _check() {
    if (_selLetter == null || _selName == null) return;
    if (_selLetter == _selName) {
      _matched.add(_selLetter!.ar);
    } else {
      _mistakes++;
    }
    _selLetter = null;
    _selName = null;
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppState>().lang;
    final won = _matched.length == _letters.length;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('pr_match'))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          Text(context.tr('match_hint'), textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Expanded(
            child: Row(children: [
              Expanded(
                child: ListView(children: [
                  for (final l in _letters)
                    _tile(
                      child: ArabicText(l.ar, size: 40),
                      matched: _matched.contains(l.ar),
                      selected: _selLetter == l,
                      onTap: () => setState(() {
                        _selLetter = l;
                        _check();
                      }),
                    ),
                ]),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ListView(children: [
                  for (final l in _names)
                    _tile(
                      child: Text(l.name(lang), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      matched: _matched.contains(l.ar),
                      selected: _selName == l,
                      onTap: () => setState(() {
                        _selName = l;
                        _check();
                      }),
                    ),
                ]),
              ),
            ]),
          ),
          Text('${context.tr('mistakes')}: $_mistakes'),
          const SizedBox(height: 8),
          if (won)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(context.tr('well_done'),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.ok)),
            ),
          FilledButton.icon(
            icon: const Icon(Icons.refresh),
            label: Text(context.tr('new_round')),
            onPressed: () => setState(_newRound),
          ),
        ]),
      ),
    );
  }

  Widget _tile({required Widget child, required bool matched, required bool selected, required VoidCallback onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        onTap: matched ? null : onTap,
        color: matched
            ? AppColors.ok.withAlpha(40)
            : selected
                ? AppColors.gold.withAlpha(70)
                : null,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        child: SizedBox(height: 56, child: Center(child: child)),
      ),
    );
  }
}
