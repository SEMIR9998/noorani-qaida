import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/arabic_data.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

class AlphabetScreen extends StatelessWidget {
  const AlphabetScreen({super.key});

  void _show(BuildContext context, Letter l, String lang) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ArabicText(l.ar, size: 120, color: AppColors.blue),
          const SizedBox(height: 4),
          ArabicText(l.nameAr, size: 30, bold: true),
          if (lang != 'ar')
            Text(l.nameAm, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (final m in [Marks.fatha, Marks.kasra, Marks.damma])
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Column(children: [
                  ArabicText('${l.ar}$m', size: 44),
                  Text(Marks.name(m, lang), style: const TextStyle(fontSize: 12)),
                ]),
              ),
          ]),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<AppState>().lang;
    final letters = ArabicData.letters;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('alphabet'))),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 110,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.85,
        ),
        itemCount: letters.length,
        itemBuilder: (context, i) {
          final l = letters[i];
          return AppCard(
            padding: const EdgeInsets.all(6),
            onTap: () => _show(context, l, lang),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Expanded(
                child: FittedBox(
                  child: ArabicText(l.ar, size: 48, color: Theme.of(context).colorScheme.primary),
                ),
              ),
              Text(l.name(lang), style: const TextStyle(fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
            ]),
          );
        },
      ),
    );
  }
}
