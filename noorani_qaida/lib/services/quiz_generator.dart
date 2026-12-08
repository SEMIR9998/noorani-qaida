import 'dart:math';

import '../core/arabic_data.dart';
import '../models/quiz.dart';

class QuizGenerator {
  QuizGenerator(this.lang, [Random? rnd]) : _r = rnd ?? Random();
  final String lang;
  final Random _r;

  static const allKinds = [
    'letters', 'harakat', 'tanween', 'madd', 'sukoon', 'shadda', 'combos'
  ];

  List<Question> generate(List<String> kinds, int count) {
    final out = <Question>[];
    var guard = 0;
    while (out.length < count && guard++ < count * 40) {
      final q = _make(kinds[_r.nextInt(kinds.length)]);
      if (q == null) continue;
      if (out.any((e) => e.key == q.key)) continue;
      out.add(q);
    }
    return out;
  }

  // ---- helpers -----------------------------------------------------------
  T _pick<T>(List<T> l) => l[_r.nextInt(l.length)];

  List<T> _sample<T>(List<T> l, int n) {
    final c = [...l]..shuffle(_r);
    return c.take(n).toList();
  }

  Question _build({
    required String promptKey,
    String promptArg = '',
    String? big,
    required String correct,
    required List<String> distractors,
    bool arabicOptions = false,
    required String explanation,
  }) {
    final opts = <String>{correct};
    for (final d in distractors) {
      if (opts.length >= 4) break;
      opts.add(d);
    }
    final list = opts.toList()..shuffle(_r);
    return Question(
      promptKey: promptKey,
      promptArg: promptArg,
      big: big,
      options: list,
      arabicOptions: arabicOptions,
      answer: list.indexOf(correct),
      explanation: explanation,
    );
  }

  Question? _make(String kind) {
    switch (kind) {
      case 'letters':
        return _r.nextBool() ? _letterName() : _letterFromName();
      case 'harakat':
        return _markIdentify([Marks.fatha, Marks.kasra, Marks.damma]);
      case 'tanween':
        return _r.nextBool()
            ? _markIdentify([Marks.fathatan, Marks.kasratan, Marks.dammatan])
            : _findMark(Marks.fathatan,
                [Marks.kasratan, Marks.dammatan, Marks.fatha, Marks.kasra]);
      case 'sukoon':
        return _r.nextBool()
            ? _markIdentify([Marks.fatha, Marks.kasra, Marks.damma, Marks.sukoon])
            : _findMark(Marks.sukoon, [Marks.fatha, Marks.kasra, Marks.damma]);
      case 'shadda':
        return _r.nextBool()
            ? _findMark(Marks.shadda,
                [Marks.fatha, Marks.kasra, Marks.damma, Marks.sukoon])
            : _shaddaVowel();
      case 'shaddaSukoon':
        return _make(_pick(['sukoon', 'shadda']));
      case 'harakatTanween':
        return _make(_pick(['harakat', 'tanween']));
      case 'madd':
        return _r.nextBool() ? _madd() : _maddOrLeen();
      case 'tanweenMadd':
        return _make(_pick(['tanween', 'madd']));
      case 'combos':
        return _combo();
      case 'mixed':
        return _make(_pick(allKinds));
    }
    return null;
  }

  // ---- generators --------------------------------------------------------
  Question _letterName() {
    final l = _pick(ArabicData.letters);
    final others = ArabicData.letters.where((e) => e != l).toList();
    return _build(
      promptKey: 'q_letter_name',
      big: l.ar,
      correct: l.name(lang),
      distractors: _sample(others, 6).map((e) => e.name(lang)).toList(),
      explanation: '${l.ar} = ${l.name(lang)}',
    );
  }

  Question _letterFromName() {
    final l = _pick(ArabicData.letters);
    final others = ArabicData.letters.where((e) => e != l).toList();
    return _build(
      promptKey: 'q_letter_from_name',
      promptArg: l.name(lang),
      correct: l.ar,
      distractors: _sample(others, 6).map((e) => e.ar).toList(),
      arabicOptions: true,
      explanation: '${l.ar} = ${l.name(lang)}',
    );
  }

  Question _markIdentify(List<String> marks) {
    final letter = _pick(ArabicData.baseChars);
    final mark = _pick(marks);
    final form = '$letter$mark';
    final names = marks.map((m) => Marks.name(m, lang)).toList();
    final correct = Marks.name(mark, lang);
    return _build(
      promptKey: 'q_mark_name',
      big: form,
      correct: correct,
      distractors: names.where((n) => n != correct).toList(),
      explanation: '$form = $correct',
    );
  }

  Question _findMark(String target, List<String> pool) {
    final letter = _pick(ArabicData.baseChars);
    final others = _sample(pool.where((m) => m != target).toList(), 3);
    final name = Marks.name(target, lang);
    return _build(
      promptKey: 'q_find_mark',
      promptArg: name,
      correct: '$letter$target',
      distractors: others.map((m) => '$letter$m').toList(),
      arabicOptions: true,
      explanation: '$letter$target = $name',
    );
  }

  Question _shaddaVowel() {
    final letter = _pick(ArabicData.baseChars);
    final vowels = [Marks.fatha, Marks.kasra, Marks.damma];
    final v = _pick(vowels);
    final form = '$letter${Marks.shadda}$v';
    final correct = Marks.name(v, lang);
    return _build(
      promptKey: 'q_shadda_vowel',
      big: form,
      correct: correct,
      distractors: vowels.map((m) => Marks.name(m, lang)).toList(),
      explanation: '$form = ${Marks.name(Marks.shadda, lang)} + $correct',
    );
  }

  Question _madd() {
    final letter = _pick(ArabicData.baseChars);
    final kinds = [
      [Marks.fatha, 'ا'],
      [Marks.damma, 'و'],
      [Marks.kasra, 'ي'],
    ];
    final k = _pick(kinds);
    final form = '$letter${k[0]}${k[1]}';
    final names = {
      'ا': ArabicData.byChar('ا')!.name(lang),
      'و': ArabicData.byChar('و')!.name(lang),
      'ي': ArabicData.byChar('ي')!.name(lang),
    };
    return _build(
      promptKey: 'q_madd_letter',
      big: form,
      correct: names[k[1]]!,
      distractors: names.values.toList(),
      explanation: '$form → ${names[k[1]]}',
    );
  }

  Question _maddOrLeen() {
    final letter = _pick(ArabicData.baseChars);
    final isMadd = _r.nextBool();
    String form;
    if (isMadd) {
      form = _pick(['$letter${Marks.fatha}ا', '$letter${Marks.damma}و', '$letter${Marks.kasra}ي']);
    } else {
      form = _pick(['$letter${Marks.fatha}و${Marks.sukoon}', '$letter${Marks.fatha}ي${Marks.sukoon}']);
    }
    final madd = lang == 'ar' ? 'مد' : 'መድ';
    final leen = lang == 'ar' ? 'لين' : 'ሊን';
    return _build(
      promptKey: 'q_madd_or_leen',
      big: form,
      correct: isMadd ? madd : leen,
      distractors: [isMadd ? leen : madd],
      explanation: '$form = ${isMadd ? madd : leen}',
    );
  }

  Question _combo() {
    final cs = ArabicData.connectors;
    final a = _pick(cs);
    var b = _pick(cs);
    while (b == a) {
      b = _pick(cs);
    }
    String nm(String c) => ArabicData.byChar(c)!.name(lang);
    String pair(String x, String y) => '${nm(x)} + ${nm(y)}';
    final correct = pair(a, b);
    final wrong = <String>[
      pair(a, _pick(cs.where((c) => c != b).toList())),
      pair(_pick(cs.where((c) => c != a).toList()), b),
      pair(b, a),
    ];
    return _build(
      promptKey: 'q_combo',
      big: '$a$b',
      correct: correct,
      distractors: wrong,
      explanation: '$a$b = $correct',
    );
  }
}
