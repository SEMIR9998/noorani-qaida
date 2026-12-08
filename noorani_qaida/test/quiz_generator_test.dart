import 'package:flutter_test/flutter_test.dart';
import 'package:noorani_qaida/core/arabic_data.dart';
import 'package:noorani_qaida/services/quiz_generator.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every question kind yields valid questions in both languages', () async {
    await ArabicData.load();
    const kinds = [
      'letters', 'harakat', 'tanween', 'harakatTanween', 'madd', 'tanweenMadd',
      'sukoon', 'shadda', 'shaddaSukoon', 'combos', 'mixed'
    ];
    for (final lang in ['am', 'ar']) {
      for (final k in kinds) {
        final qs = QuizGenerator(lang).generate([k], 8);
        expect(qs, isNotEmpty, reason: '$k/$lang');
        for (final q in qs) {
          expect(q.options.length, greaterThanOrEqualTo(2));
          expect(q.answer, inInclusiveRange(0, q.options.length - 1));
          expect(q.options.toSet().length, q.options.length);
        }
      }
    }
  });
}
