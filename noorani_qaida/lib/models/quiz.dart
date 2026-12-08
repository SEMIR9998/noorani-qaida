class Question {
  final String promptKey;
  final String promptArg;
  final String? big;
  final List<String> options;
  final bool arabicOptions;
  final int answer;
  final String explanation;

  const Question({
    required this.promptKey,
    this.promptArg = '',
    this.big,
    required this.options,
    this.arabicOptions = false,
    required this.answer,
    required this.explanation,
  });

  String get key => '$promptKey|$promptArg|${big ?? ''}|${options[answer]}';
}

class QuizConfig {
  /// null for the final assessment / free practice.
  final int? lessonNumber;
  final List<String> kinds;
  final int count;
  final bool save;
  final String titleKey;
  final String titleArg;

  const QuizConfig({
    this.lessonNumber,
    required this.kinds,
    this.count = 8,
    this.save = true,
    this.titleKey = 'quiz',
    this.titleArg = '',
  });
}

class QuizResult {
  final int id;
  final int? lessonNumber;
  final int score;
  final int total;
  final DateTime takenAt;
  const QuizResult(this.id, this.lessonNumber, this.score, this.total, this.takenAt);
  double get percent => total == 0 ? 0 : score / total;
}
