import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkish_universe/core/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final dir = Directory.systemTemp.createTempSync('ui_lang_first');
  setUpAll(() => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path));
  tearDownAll(() => dir.deleteSync(recursive: true));

  test('첫 실행 — 고른 값이 없으면 기기 언어로 짐작하고 고르기 화면은 그대로 나온다', () async {
    SharedPreferences.setMockInitialValues({});
    await UiLang.init();
    expect(UiLang.guess(), 'en'); // 시험 기기 = en_US
    expect(UiLang.code, 'en');
    expect(UiLang.notifier.value, 'en');
    expect(UiLang.chosen, isFalse);
    for (final s in [
      '터키어유니버스',
      '그림을 내려받는 중',
      '그림 내려받기',
      '처음 한 번만 그림을 내려받습니다. 다음부터는 바로 열립니다.',
      '장면 그림과 낱말 그림을 미리 받아 두면 빠르고 데이터 없이도 보입니다. 모바일 데이터라면 Wi-Fi 에서 받는 것을 권합니다.',
      '나중에 — 멈추고 앱 먼저 열기',
      '나중에 — 그림은 볼 때 받기',
      '언어를 골라 주세요',
    ]) {
      expect(tr(s), isNot(matches(RegExp('[가-힣]'))), reason: s);
    }
    expect(trf('그림 {0}장 · 약 {1}MB', [120, 45]), isNot(matches(RegExp('[가-힣]'))));
    expect(trf('받기 (약 {0}MB)', [45]), isNot(matches(RegExp('[가-힣]'))));
  });

  test('고른 값이 있으면 기기 언어와 상관없이 그것을 쓴다', () async {
    SharedPreferences.setMockInitialValues({'tr_app_lang': 'ko'});
    await UiLang.init();
    expect(UiLang.code, 'ko');
    expect(UiLang.chosen, isTrue);
  });

  test('기기 언어 짐작 — 한국어는 한국어, 없는 말은 영어', () {
    expect(UiLang.guess(const Locale('ko', 'KR')), 'ko');
    expect(UiLang.guess(const Locale('ja', 'JP')), 'ja');
    expect(UiLang.guess(const Locale('zh', 'TW')), 'zh-Hant');
    expect(UiLang.guess(const Locale('tl', 'PH')), 'fil');
    expect(UiLang.guess(const Locale('sv', 'SE')), 'en');
  });
}
