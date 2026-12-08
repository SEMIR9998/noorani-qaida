import 'package:flutter/material.dart';

import '../core/arabic_data.dart';
import '../models/lesson.dart';
import '../models/quiz.dart';
import '../services/database_service.dart';

class AppState extends ChangeNotifier {
  final DatabaseService _db = DatabaseService.instance;

  bool loaded = false;
  String? error;
  String lang = 'am';
  ThemeMode themeMode = ThemeMode.light;
  int tabIndex = 0;

  List<Lesson> lessons = [];
  List<ReadingItem> reading = [];
  Set<int> completed = {};
  List<QuizResult> results = [];
  int? lastLesson;

  Future<void> init() async {
    try {
      await ArabicData.load();
      await _db.seedIfEmpty();
      lang = await _db.getSetting('lang') ?? 'am';
      themeMode = _parseTheme(await _db.getSetting('theme'));
      final last = await _db.getSetting('last_lesson');
      lastLesson = last == null ? null : int.tryParse(last);
      await _reload();
      loaded = true;
    } catch (e) {
      error = e.toString();
    }
    notifyListeners();
  }

  Future<void> _reload() async {
    lessons = await _db.lessons();
    reading = await _db.reading();
    completed = await _db.completedLessons();
    results = await _db.results();
  }

  ThemeMode _parseTheme(String? v) {
    switch (v) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      default:
        return ThemeMode.light;
    }
  }

  // derived ------------------------------------------------------------------
  int get total => lessons.length;
  int get done => completed.length;
  double get progress => total == 0 ? 0 : done / total;

  Lesson? lessonByNumber(int n) {
    for (final l in lessons) {
      if (l.number == n) return l;
    }
    return null;
  }

  Lesson? get firstIncomplete {
    for (final l in lessons) {
      if (!completed.contains(l.number)) return l;
    }
    return null;
  }

  /// Where "Continue learning" should go.
  Lesson? get continueLesson {
    final last = lastLesson == null ? null : lessonByNumber(lastLesson!);
    if (last != null && !completed.contains(last.number)) return last;
    return firstIncomplete ?? last ?? (lessons.isEmpty ? null : lessons.first);
  }

  /// Today's suggestion: next unfinished lesson, otherwise a rotating review.
  Lesson? get dailyRecommendation {
    final next = firstIncomplete;
    if (next != null) return next;
    if (lessons.isEmpty) return null;
    final day = DateTime.now().difference(DateTime(DateTime.now().year)).inDays;
    return lessons[day % lessons.length];
  }

  int? bestScorePercent(int lessonNumber) {
    final r = results.where((e) => e.lessonNumber == lessonNumber).toList();
    if (r.isEmpty) return null;
    r.sort((a, b) => b.percent.compareTo(a.percent));
    return (r.first.percent * 100).round();
  }

  // actions ------------------------------------------------------------------
  void setTab(int i) {
    tabIndex = i;
    notifyListeners();
  }

  Future<void> setLang(String l) async {
    lang = l;
    notifyListeners();
    await _db.setSetting('lang', l);
  }

  Future<void> setTheme(ThemeMode m) async {
    themeMode = m;
    notifyListeners();
    await _db.setSetting('theme', m == ThemeMode.dark ? 'dark' : m == ThemeMode.system ? 'system' : 'light');
  }

  Future<void> openLesson(int number) async {
    lastLesson = number;
    await _db.setSetting('last_lesson', '$number');
    notifyListeners();
  }

  Future<void> setCompleted(int number, bool value) async {
    await _db.setCompleted(number, value);
    completed = await _db.completedLessons();
    notifyListeners();
  }

  Future<void> saveResult(int? lesson, int score, int total) async {
    await _db.saveResult(lesson, score, total);
    results = await _db.results();
    notifyListeners();
  }

  Future<void> resetProgress() async {
    await _db.resetProgress();
    lastLesson = null;
    await _reload();
    notifyListeners();
  }

  Future<void> updateLesson(Lesson l) async {
    await _db.updateLessonText(l);
    await _reload();
    notifyListeners();
  }

  Future<int> importLessons(String text) async {
    final n = await _db.importLessons(text);
    await _reload();
    notifyListeners();
    return n;
  }
}
