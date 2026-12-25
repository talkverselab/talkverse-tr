// 낱말 뜻은 화면 문구 번역보다 낱말 번역이 먼저 — 주제별 단어 「Evet = 네」가 영어 화면에 「your」로 나왔다(2026-12-26).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkish_universe/core/l10n.dart';
import 'package:turkish_universe/services/dialogue_audio.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('표시 글자(💡·✎)를 앞에 붙인 메모도 옮겨진다', () async {
    SharedPreferences.setMockInitialValues({});
    await UiLang.init();
    await UiLang.set('en');
    final t = tr('설정');
    expect(t, isNot('설정'));
    expect(tr('💡 설정'), '💡 $t');
    expect(tr('✎ 설정'), '✎ $t');
    await UiLang.set('ko');
  });

  test('녹음 글과 대사 — 모자(^) 차이는 같은 문장으로 본다', () {
    expect(DialogueAudio.sameText('Bir hikaye anlatayım.', 'Bir hikâye anlatayım.'), isTrue);
    expect(DialogueAudio.sameText('Bir hikaye anlatayım.', 'Bir masal anlatayım.'), isFalse);
  });

  test('낱말 뜻을 그리는 화면은 한국어 뜻을 바로 그리지 않는다', () {
    for (final f in ['topic_vocab_screen', 'word_flashcard_screen', 'word_freq_screen']) {
      final s = File('lib/screens/$f.dart').readAsStringSync();
      expect(RegExp(r"(Text\(\s*|: )(word|w)\.(ko|meaningKo!?),").hasMatch(s), isFalse, reason: f);
    }
    expect(File('lib/widgets/lemma_chips.dart').readAsStringSync(), isNot(contains('gloss: found[l.base]?.meaningKo')));
  });

  test('화면 언어 21개 — 주제별 단어의 뜻이 낱말 번역 원고에 있고 한글이 없음', () {
    final words = <(String, String)>[];
    void walk(Object? o) {
      if (o is Map) {
        if (o['tx'] is String && o['ko'] is String) words.add((o['tx'] as String, o['ko'] as String));
        o.values.forEach(walk);
      } else if (o is List) {
        o.forEach(walk);
      }
    }

    walk(json.decode(File('assets/data/vocab/travel_words.json').readAsStringSync()));
    expect(words.length, greaterThan(20));
    final langs = Directory('data/i18n/content_tr').listSync().whereType<Directory>().toList();
    expect(langs.length, 21);
    for (final d in langs) {
      final all = <String, dynamic>{
        for (final f in d.listSync().whereType<File>().where((f) => f.path.endsWith('.json'))) ...json.decode(f.readAsStringSync()) as Map<String, dynamic>,
      };
      for (final (tx, ko) in words) {
        final v = '${all['$tx|$ko'] ?? all[ko] ?? ''}';
        expect(v.isNotEmpty && !RegExp('[가-힣]').hasMatch(v), isTrue, reason: '${d.path} $tx $ko');
      }
    }
  });
}
