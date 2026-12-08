import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/lesson.dart';
import '../models/quiz.dart';

/// Local SQLite storage: lessons, progress, quiz results, settings, reading.
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Database? _db;

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    String dir;
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      dir = (await getApplicationSupportDirectory()).path;
      await Directory(dir).create(recursive: true);
    } else {
      dir = await getDatabasesPath();
    }
    return openDatabase(
      p.join(dir, 'noorani_qaida.db'),
      version: 1,
      onCreate: (d, v) async {
        await d.execute('''CREATE TABLE lessons(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          number INTEGER NOT NULL UNIQUE,
          title_ar TEXT NOT NULL, title_am TEXT NOT NULL, desc_am TEXT NOT NULL,
          pages TEXT NOT NULL, samples TEXT NOT NULL, quiz_kinds TEXT NOT NULL,
          edited INTEGER NOT NULL DEFAULT 0)''');
        await d.execute('''CREATE TABLE progress(
          lesson_number INTEGER PRIMARY KEY,
          completed INTEGER NOT NULL DEFAULT 0,
          updated_at INTEGER NOT NULL)''');
        await d.execute('''CREATE TABLE quiz_results(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          lesson_number INTEGER, score INTEGER NOT NULL,
          total INTEGER NOT NULL, taken_at INTEGER NOT NULL)''');
        await d.execute(
            'CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT NOT NULL)');
        await d.execute('''CREATE TABLE reading(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          text TEXT NOT NULL, note TEXT NOT NULL DEFAULT '')''');
      },
    );
  }

  /// Fills the lesson tables from the bundled JSON the first time the app runs.
  Future<void> seedIfEmpty() async {
    final d = await db;
    final n = Sqflite.firstIntValue(await d.rawQuery('SELECT COUNT(*) FROM lessons')) ?? 0;
    if (n > 0) return;
    final raw = await rootBundle.loadString('assets/data/lessons.json');
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final batch = d.batch();
    for (final e in data['lessons'] as List) {
      batch.insert('lessons', Lesson.fromJson(Map<String, dynamic>.from(e as Map)).toRow());
    }
    for (final e in (data['reading'] ?? const []) as List) {
      batch.insert('reading', {'text': e['text'], 'note': e['note'] ?? ''});
    }
    await batch.commit(noResult: true);
  }

  Future<List<Lesson>> lessons() async {
    final d = await db;
    final rows = await d.query('lessons', orderBy: 'number ASC');
    return rows.map(Lesson.fromRow).toList();
  }

  Future<void> updateLessonText(Lesson l) async {
    final d = await db;
    await d.update(
      'lessons',
      {'title_ar': l.titleAr, 'title_am': l.titleAm, 'desc_am': l.descAm, 'edited': 1},
      where: 'number = ?',
      whereArgs: [l.number],
    );
  }

  /// Imports/overwrites lessons from JSON text. Throws FormatException if invalid.
  Future<int> importLessons(String text) async {
    final dynamic data = jsonDecode(text);
    final List list = data is Map ? (data['lessons'] as List) : (data as List);
    final lessons = [
      for (final e in list)
        Lesson.fromJson(Map<String, dynamic>.from(e as Map)).copyWith(edited: true)
    ];
    final d = await db;
    final batch = d.batch();
    for (final l in lessons) {
      batch.insert('lessons', l.toRow(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
    return lessons.length;
  }

  Future<List<ReadingItem>> reading() async {
    final d = await db;
    final rows = await d.query('reading', orderBy: 'id ASC');
    return rows.map((r) => ReadingItem(r['text'] as String, (r['note'] ?? '') as String)).toList();
  }

  // progress -----------------------------------------------------------------
  Future<Set<int>> completedLessons() async {
    final d = await db;
    final rows = await d.query('progress', where: 'completed = 1');
    return rows.map((r) => r['lesson_number'] as int).toSet();
  }

  Future<void> setCompleted(int number, bool done) async {
    final d = await db;
    await d.insert(
      'progress',
      {
        'lesson_number': number,
        'completed': done ? 1 : 0,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> saveResult(int? lesson, int score, int total) async {
    final d = await db;
    await d.insert('quiz_results', {
      'lesson_number': lesson,
      'score': score,
      'total': total,
      'taken_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<QuizResult>> results() async {
    final d = await db;
    final rows = await d.query('quiz_results', orderBy: 'taken_at DESC');
    return rows
        .map((r) => QuizResult(
              r['id'] as int,
              r['lesson_number'] as int?,
              r['score'] as int,
              r['total'] as int,
              DateTime.fromMillisecondsSinceEpoch(r['taken_at'] as int),
            ))
        .toList();
  }

  Future<void> resetProgress() async {
    final d = await db;
    await d.delete('progress');
    await d.delete('quiz_results');
    await d.delete('settings', where: 'key = ?', whereArgs: ['last_lesson']);
  }

  // settings -----------------------------------------------------------------
  Future<String?> getSetting(String key) async {
    final d = await db;
    final rows = await d.query('settings', where: 'key = ?', whereArgs: [key]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> setSetting(String key, String value) async {
    final d = await db;
    await d.insert('settings', {'key': key, 'value': value},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
