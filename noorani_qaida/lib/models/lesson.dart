import 'dart:convert';

class Sample {
  final String ar;
  final String am;
  const Sample(this.ar, this.am);
  Map<String, dynamic> toJson() => {'ar': ar, 'am': am};
  factory Sample.fromJson(Map<String, dynamic> j) =>
      Sample(j['ar'] as String, (j['am'] ?? '') as String);
}

class Lesson {
  final int number;
  final String titleAr;
  final String titleAm;
  final String descAm;
  final List<String> pages;
  final List<Sample> samples;
  final List<String> quizKinds;
  final bool edited;

  const Lesson({
    required this.number,
    required this.titleAr,
    required this.titleAm,
    required this.descAm,
    required this.pages,
    required this.samples,
    required this.quizKinds,
    this.edited = false,
  });

  Lesson copyWith({String? titleAr, String? titleAm, String? descAm, bool? edited}) =>
      Lesson(
        number: number,
        titleAr: titleAr ?? this.titleAr,
        titleAm: titleAm ?? this.titleAm,
        descAm: descAm ?? this.descAm,
        pages: pages,
        samples: samples,
        quizKinds: quizKinds,
        edited: edited ?? this.edited,
      );

  Map<String, Object?> toRow() => {
        'number': number,
        'title_ar': titleAr,
        'title_am': titleAm,
        'desc_am': descAm,
        'pages': jsonEncode(pages),
        'samples': jsonEncode(samples.map((e) => e.toJson()).toList()),
        'quiz_kinds': jsonEncode(quizKinds),
        'edited': edited ? 1 : 0,
      };

  factory Lesson.fromRow(Map<String, Object?> r) => Lesson(
        number: r['number'] as int,
        titleAr: r['title_ar'] as String,
        titleAm: r['title_am'] as String,
        descAm: r['desc_am'] as String,
        pages: (jsonDecode(r['pages'] as String) as List).cast<String>(),
        samples: [
          for (final e in jsonDecode(r['samples'] as String) as List)
            Sample.fromJson(Map<String, dynamic>.from(e as Map))
        ],
        quizKinds: (jsonDecode(r['quiz_kinds'] as String) as List).cast<String>(),
        edited: (r['edited'] as int) == 1,
      );

  /// Parses the JSON lesson format used by assets/data/lessons.json.
  factory Lesson.fromJson(Map<String, dynamic> j) {
    final number = j['number'];
    if (number is! int) throw const FormatException('number');
    final titleAr = j['titleAr'];
    final titleAm = j['titleAm'];
    if (titleAr is! String || titleAm is! String) {
      throw FormatException('titleAr/titleAm missing in lesson $number');
    }
    return Lesson(
      number: number,
      titleAr: titleAr,
      titleAm: titleAm,
      descAm: (j['descAm'] ?? '') as String,
      pages: ((j['pages'] ?? const []) as List).cast<String>(),
      samples: [
        for (final e in (j['samples'] ?? const []) as List)
          Sample.fromJson(Map<String, dynamic>.from(e as Map))
      ],
      quizKinds: ((j['quizKinds'] ?? const ['mixed']) as List).cast<String>(),
    );
  }
}

class ReadingItem {
  final String text;
  final String note;
  const ReadingItem(this.text, this.note);
}
