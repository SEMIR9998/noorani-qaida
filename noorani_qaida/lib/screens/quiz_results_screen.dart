import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../models/quiz.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'quiz_screen.dart';

class QuizResultsScreen extends StatelessWidget {
  final QuizConfig config;
  final int score;
  final int total;
  const QuizResultsScreen({super.key, required this.config, required this.score, required this.total});

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0 : (score / total * 100).round();
    final good = pct >= 70;
    final color = good ? AppColors.ok : (pct >= 50 ? AppColors.gold : AppColors.bad);
    final msgKey = pct >= 90 ? 'result_great' : pct >= 70 ? 'result_good' : pct >= 50 ? 'result_ok' : 'result_retry';
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('results')), automaticallyImplyLeading: false),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            const Spacer(),
            SizedBox(
              width: 170,
              height: 170,
              child: Stack(alignment: Alignment.center, children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: total == 0 ? 0 : score / total,
                    strokeWidth: 12,
                    color: color,
                    backgroundColor: color.withAlpha(40),
                  ),
                ),
                Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('$pct%', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: color)),
                  Text('$score / $total', style: const TextStyle(fontSize: 16)),
                ]),
              ]),
            ),
            const SizedBox(height: 24),
            Text(context.tr(msgKey),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            if (!config.save)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(context.tr('practice_not_saved'), style: const TextStyle(fontSize: 12)),
              ),
            const Spacer(),
            FilledButton.icon(
              icon: const Icon(Icons.refresh),
              label: Text(context.tr('try_again')),
              onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => QuizScreen(config: config)),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              icon: const Icon(Icons.home),
              label: Text(context.tr('back_home')),
              onPressed: () {
                context.read<AppState>().setTab(0);
                Navigator.of(context).popUntil((r) => r.isFirst);
              },
            ),
          ]),
        ),
      ),
    );
  }
}
