import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkish_universe/core/l10n.dart';
import 'package:turkish_universe/services/learner_prefs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('화면 언어 목록 29개 — 한국어 + 번역 20개 + 베트남어 + 12-13 추가 7개(가르치는 터키어는 없음), 아랍어·페르시아어만 RTL', () {
    final codes = [for (final l in UiLang.langs) l.$1];
    expect(codes.first, 'ko');
    expect(codes.length, 29);
    expect(codes, containsAll(['en', 'ja', 'zh-Hant', 'th', 'id', 'ms', 'fil', 'my', 'km', 'lo', 'hi', 'uz', 'kk', 'mn', 'es', 'pt', 'de', 'fr', 'it', 'nl', 'vi']));
    expect(codes.sublist(22), ['zh-Hans', 'ru', 'pl', 'hu', 'el', 'ar', 'fa']);
    expect(codes, isNot(contains('tr')));
    expect(codes, isNot(contains('zh'))); // 옛 간체(앱 안 사전)는 zh-Hans 로 바뀜
    expect(codes.toSet().length, codes.length);
    expect(codes.where(UiLang.isRtl).toList(), ['ar', 'fa']);
  });

  test('옛 简体中文(zh) 설정은 간체(zh-Hans)로 이어받고, 아랍어는 RTL·화살표 ←', () async {
    SharedPreferences.setMockInitialValues({'app_lang': 'zh'});
    await UiLang.init();
    expect(UiLang.code, 'zh-Hans');
    expect(UiLang.chosen, isTrue);
    expect(UiLang.rtl, isFalse);
    expect(arrowFwd, '→');
    await UiLang.set('ar');
    expect(UiLang.rtl, isTrue);
    expect(arrowFwd, '←');
    await UiLang.set('ko');
  });

  test('번역 묶음 — 목록의 언어마다 있고, 자리표가 원문과 같고 한글이 남지 않음', () {
    final ph = RegExp(r'\{\d+\}'), han = RegExp('[가-힣]');
    for (final (code, _, _) in UiLang.langs) {
      if (code == 'ko') continue;
      final f = File('assets/data/i18n/$code.json');
      expect(f.existsSync(), isTrue, reason: code);
      final s = (json.decode(f.readAsStringSync()) as Map)['s'] as Map;
      if (code != 'vi') expect(s.length, greaterThan(150), reason: code); // 번역이 덜 끝난 언어는 없는 문장이 한국어로 나온다
      s.forEach((k, v) {
        expect(han.hasMatch(v as String), isFalse, reason: '$code $k');
        expect(ph.allMatches(v).map((m) => m[0]).toList()..sort(), ph.allMatches(k as String).map((m) => m[0]).toList()..sort(), reason: '$code $k');
      });
    }
  });

  test('고른 언어로 옮김 — 묶음에 없으면 한국어 그대로, 한국어로 돌아오면 원문', () async {
    SharedPreferences.setMockInitialValues({});
    await UiLang.init();
    expect(UiLang.chosen, isFalse);
    expect(tr('설정'), '설정');
    await UiLang.set('en');
    expect(UiLang.chosen, isTrue);
    expect(tr('설정'), isNot('설정'));
    expect(trf('{0}회', [3]), 'Lesson 3');
    expect(tr('묶음에 없는 문장이에요'), '묶음에 없는 문장이에요');
    expect(tr('Merhaba'), 'Merhaba');
    await UiLang.set('ko');
    expect(tr('설정'), '설정');
  });

  test('이름 자리표가 든 뜻은 옮긴 뒤에 채운다 — 한국어 화면은 조사까지 맞춰 채움', () async {
    SharedPreferences.setMockInitialValues({});
    await UiLang.init();
    expect(LearnerPrefs.fill('저는 {name}이에요.', 'ko'), '저는 알렉스예요.');
    await UiLang.set('en');
    expect(LearnerPrefs.fill('번역 묶음에 없는 {name}이에요.', 'ko'), contains('알렉스')); // 묶음에 없으면 한국어 그대로
    await UiLang.set('ko');
  });
}
