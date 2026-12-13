import 'package:flutter_test/flutter_test.dart';
import 'package:turkish_universe/services/speak_match.dart';

/// 터키어 대문자 İ 가 「i + 윗점」 두 글자로 바뀌어 옳게 말해도 틀리던 것(외부 리뷰 12-13).
void main() {
  test('İ 는 i 한 글자로 맞춘다', () {
    expect(SpeakMatch.words('İyiyim.'), ['iyiyim']);
    expect(SpeakMatch.words('İstanbul'), SpeakMatch.words('istanbul'));
    expect(SpeakMatch.score('İyi akşamlar.', 'iyi akşamlar'), 1.0);
  });
  test('I 는 ı 로 낮춘 뒤 같은 규칙', () {
    expect(SpeakMatch.words('Işık'), SpeakMatch.words('ışık'));
  });
}
