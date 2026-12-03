import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkish_universe/widgets/episode_intro.dart';
import 'package:turkish_universe/widgets/lemma_text.dart';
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

  test('주제 묶음 표 — 서버 원고의 topics 로 차례·이름을 바꾸고, 없으면 기본값', () {
    DialogueService.applyTopics([
      {'key': 'travel', 'ko': '여행', 'emoji': '✈️'},
      {'key': 'life', 'ko': '생활'},
      {'key': 'chat', 'ko': '채팅', 'emoji': '💬'},
    ]);
    expect(DialogueService.islands.take(3), ['travel', 'life', 'chat']);
    expect(DialogueService.islands, contains('love')); // 표에 없는 옛 주제도 뒤에 남는다
    expect(DialogueService.islandKo['chat'], '채팅');
    DialogueService.applyTopics(null);
    expect(DialogueService.islands.first, 'survival');
    expect(DialogueService.islandKo.containsKey('chat'), isFalse);
  });

  test('누적 단어 — 편의 단계보다 앞 구간 낱말은 새 낱말이 아님', () {
    expect(LemmaText.isNew('R1', 'R0'), isFalse); // L0 낱말, L1 편
    expect(LemmaText.isNew('R2', 'R1'), isTrue); // L1 낱말, L1 편
    expect(LemmaText.isNew('R2', 'R2'), isFalse); // L1 낱말, L2 편
    expect(LemmaText.isNew('R4', 'R3'), isTrue); // L3 낱말, L3 편
    expect(LemmaText.isNew('conv', 'R3'), isTrue); // 회화에만 나오는 말
    expect(LemmaText.isNew('R1', null), isTrue); // 단계를 안 주면 옛 동작(전부 밑줄)
  });

  test('문법 한 장 — 편 대사에서 문법 사항을 뽑는다(많이 나온 것부터, 다섯 개까지)', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final points = await EpisodeGrammarIntro.points();
    expect(points.length, greaterThan(10));
    GrammarPoint p(String id) => points.firstWhere((x) => x.id == id);
    expect(p('iyor').matches('gidiyorum'), isTrue);
    expect(p('neg').matches('bilmiyorum'), isTrue);
    expect(p('past').matches('günaydın'), isFalse); // 꼴만 닮은 낱말은 뺀다
    expect(p('le').matches('söyle'), isFalse);
    expect(p('mi').matches('misiniz'), isTrue);
    await DialogueService.instance.ensureLoaded();
    var some = 0;
    for (final d in DialogueService.instance.all) {
      final hits = EpisodeGrammarIntro.hitsOf(d, points);
      expect(hits.length, lessThanOrEqualTo(EpisodeGrammarIntro.max));
      for (var i = 1; i < hits.length; i++) {
        expect(hits[i - 1].count, greaterThanOrEqualTo(hits[i].count));
      }
      if (hits.isNotEmpty) some++;
    }
    expect(some, greaterThan(DialogueService.instance.all.length * 0.9)); // 거의 모든 편에 문법 한 장이 나온다
  });

  test('L0 문장 녹음: 묶음 l0 의 문장 번호로 찾고, 문장이 다르면 기기 음성으로 넘긴다', () {
    final a = DialogueAudio.instance;
    expect(a.apply('{"items":[{"episode":"l0","turn":5,"voice":"f","key":"audio/tr/l0/005_f.mp4","ms":700,"text":"Teşekkür ederim."}]}'), isTrue);
    expect(a.lineAt('l0', 5, 'Teşekkür ederim.')?.key, 'audio/tr/l0/005_f.mp4');
    expect(a.lineAt('l0', 5, 'Rica ederim.'), isNull);
    expect(a.lineAt('l0', 6, 'Teşekkür ederim.'), isNull);
  });
}
