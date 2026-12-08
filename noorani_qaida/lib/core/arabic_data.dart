import 'dart:convert';
import 'package:flutter/services.dart';

class Letter {
  final String ar;
  final String nameAr;
  final String nameAm;
  const Letter(this.ar, this.nameAr, this.nameAm);
  String name(String lang) => lang == 'ar' ? nameAr : nameAm;
}

class Marks {
  static const fatha = '\u064E';
  static const kasra = '\u0650';
  static const damma = '\u064F';
  static const fathatan = '\u064B';
  static const kasratan = '\u064D';
  static const dammatan = '\u064C';
  static const sukoon = '\u0652';
  static const shadda = '\u0651';

  static const _am = {
    fatha: 'ፈትሓ',
    kasra: 'ከስራ',
    damma: 'ዳማ',
    fathatan: 'ፈትሓታን',
    kasratan: 'ከስራታን',
    dammatan: 'ዳማታን',
    sukoon: 'ሱኩን',
    shadda: 'ሸዳ',
  };
  static const _ar = {
    fatha: 'فتحة',
    kasra: 'كسرة',
    damma: 'ضمة',
    fathatan: 'فتحتان',
    kasratan: 'كسرتان',
    dammatan: 'ضمتان',
    sukoon: 'سكون',
    shadda: 'شدة',
  };
  static String name(String mark, String lang) =>
      (lang == 'ar' ? _ar : _am)[mark] ?? mark;
}

class ArabicData {
  static List<Letter> letters = const [];

  static Future<void> load() async {
    if (letters.isNotEmpty) return;
    final raw = await rootBundle.loadString('assets/data/letters.json');
    final list = jsonDecode(raw) as List;
    letters = [
      for (final e in list)
        Letter(e['ar'] as String, e['nameAr'] as String, e['nameAm'] as String)
    ];
  }

  static Letter? byChar(String c) {
    for (final l in letters) {
      if (l.ar == c) return l;
    }
    return null;
  }

  /// Letters that accept harakat/tanween in drills.
  static const baseChars = [
    'ب', 'ت', 'ث', 'ج', 'ح', 'خ', 'د', 'ذ', 'ر', 'ز', 'س', 'ش', 'ص', 'ض',
    'ط', 'ظ', 'ع', 'غ', 'ف', 'ق', 'ك', 'ل', 'م', 'ن', 'ه'
  ];

  /// Letters that connect to the following letter (used for combinations).
  static const connectors = [
    'ب', 'ت', 'ث', 'ن', 'ي', 'ج', 'ح', 'خ', 'س', 'ش', 'ص', 'ض', 'ط', 'ظ',
    'ع', 'غ', 'ف', 'ق', 'ك', 'ل', 'م'
  ];
}
