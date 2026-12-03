import 'package:flutter_test/flutter_test.dart';
import 'package:turkish_universe/screens/sense_course_screen.dart';
import 'package:turkish_universe/services/dialogue_audio.dart';
import 'package:turkish_universe/services/dialogue_service.dart';

void main() {
  test('녹음 문장과 대사 견주기 — 구두점·대소문자 무시, {name} 자리는 어떤 이름과도 맞음', () {
    expect(DialogueAudio.sameText('Hadi ver fincanı, falına bakayım.', 'Hadi ver fincanı falına bakayım'), isTrue);
    expect(DialogueAudio.sameText('Merhaba Aleks, nasılsın?', 'Merhaba {name}, nasılsın?'), isTrue);
    expect(DialogueAudio.sameText('IŞIK açık', 'ışık açık'), isTrue);
    expect(DialogueAudio.sameText('Merhaba Aleks, nasılsın?', 'Selam {name}, nasılsın?'), isFalse);
    expect(DialogueAudio.sameText('Çay içelim.', 'Kahve içelim.'), isFalse);
  });

  test('서버 목록 → 편·턴으로 찾고, 원고가 바뀐 턴은 녹음을 쓰지 않음', () {
    final a = DialogueAudio.instance;
    expect(a.apply('{"base":"https://x/art/","items":[{"episode":"e1","turn":1,"voice":"m","key":"audio/tr/e1/01_m.mp4?v=1","ms":900,"text":"Çay içelim."}]}'), isTrue);
    DialogueTurn t(String tl) => DialogueTurn.fromJson({'num': 1, 'speaker': 'A', 'tl': tl, 'ko': ''});
    expect(a.line('e1', t('Çay içelim!'))?.key, 'audio/tr/e1/01_m.mp4?v=1');
    expect(a.line('e1', t('Kahve içelim.')), isNull);
    expect(a.line('e2', t('Çay içelim.')), isNull);
    expect(a.apply('{"items":[]}'), isFalse);
  });

  test('언어감각 영상 자리 — 원고의 video 가 먼저, 없으면 급 번호에서', () {
    expect(ServerLessonVideo.urlFor('L3-1'), 'https://auth.talkverse.uk/art/video/tr/sense_L3.mp4');
    expect(ServerLessonVideo.urlFor('L3-1', 'sense_new'), 'https://auth.talkverse.uk/art/video/tr/sense_new.mp4');
    expect(ServerLessonVideo.urlFor('L3-1', 'https://a/b.mp4'), 'https://a/b.mp4');
    expect(ServerLessonVideo.urlFor('x'), isNull);
  });
}
