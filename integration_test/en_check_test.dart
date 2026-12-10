// 영어 화면 네 곳 확인(uk 12-10 EN_SCREEN_CHECK) — 언어감각·접사·커리큘럼·글자 설명을 영어 화면으로 찍는다.
// 원본: 심사 리뷰용 화면 찍기(uk 12-08) — 실제 앱을 화면마다 열고 'SHOT:<이름>' 을 찍는다.
// 실행: python3 tools/pane_shots.py <UDID> <출력폴더> integration_test/review_shots_test.dart
// 화면을 못 찾으면 그 컷만 건너뛰고(SKIP:) 다음으로 간다.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:turkish_universe/core/ui_lang.dart';
import 'package:turkish_universe/embed.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  Future<void> wait(WidgetTester t, int ms) async {
    final end = DateTime.now().add(Duration(milliseconds: ms));
    while (DateTime.now().isBefore(end)) {
      await t.pump(const Duration(milliseconds: 100));
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester t, String name) async {
    await wait(t, 1800);
    // ignore: avoid_print
    print('SHOT:$name');
    await wait(t, 2200);
  }

  /// 첫 실행 화면(그림 내려받기 → 화면 언어 고르기)을 지나 홈으로.
  Future<void> pastFirstRun(WidgetTester t) async {
    for (var i = 0; i < 3; i++) {
      final later = find.textContaining(UiLang.tr('나중에'));
      if (later.evaluate().isNotEmpty) {
        await t.tap(later.first, warnIfMissed: false);
        await wait(t, 2500);
        continue;
      }
      final ok = find.textContaining('OK · ');
      if (ok.evaluate().isNotEmpty) {
        await t.tap(ok.first, warnIfMissed: false);
        await wait(t, 3000);
        continue;
      }
      break;
    }
  }

  /// 맨 위로 굴린다(앞 단계에서 내려가 있으면 위쪽 칸을 못 찾는다).
  Future<void> top(WidgetTester t) async {
    final sc = find.byType(Scrollable);
    if (sc.evaluate().isEmpty) return;
    for (var i = 0; i < 4; i++) {
      try {
        await t.drag(sc.first, const Offset(0, 700), warnIfMissed: false);
      } catch (_) {}
      await wait(t, 400);
    }
  }

  /// 맨 아래까지 굴린다.
  Future<void> down(WidgetTester t) async {
    final sc = find.byType(Scrollable);
    if (sc.evaluate().isEmpty) return;
    for (var i = 0; i < 4; i++) {
      try {
        await t.drag(sc.last, const Offset(0, -700), warnIfMissed: false);
      } catch (_) {}
      await wait(t, 400);
    }
  }

  Future<void> home(WidgetTester t) async {
    for (var i = 0; i < 6; i++) {
      final navs = find.byType(Navigator);
      var popped = false;
      for (final e in navs.evaluate().toList().reversed) {
        final n = (e as StatefulElement).state as NavigatorState;
        if (n.canPop()) {
          n.pop();
          popped = true;
          break;
        }
      }
      await wait(t, 600);
      if (!popped) break;
    }
  }

  /// [text] 가 보이게 굴려서 누른다. 못 찾으면 false.
  Future<bool> tapText(WidgetTester t, String text, {bool contains = false, bool last = true}) async {
    Finder f = contains ? find.textContaining(text) : find.text(text);
    if (f.evaluate().isEmpty) {
      final sc = find.byType(Scrollable);
      if (sc.evaluate().isNotEmpty) {
        try {
          await t.scrollUntilVisible(f, 300, scrollable: sc.first, maxScrolls: 25);
        } catch (_) {}
      }
    }
    if (f.evaluate().isEmpty) {
      // ignore: avoid_print
      print('SKIP:$text');
      return false;
    }
    final one = last ? f.last : f.first;
    try {
      await t.ensureVisible(one);
      await wait(t, 300);
      await t.tap(one, warnIfMissed: false);
    } catch (_) {
      // ignore: avoid_print
      print('SKIP:$text');
      return false;
    }
    await wait(t, 1800);
    return true;
  }

  Future<void> menu(WidgetTester t, String n, String label, {List<String> then = const [], bool contains = false}) async {
    await home(t);
    await tapText(t, '홈'.isEmpty ? '' : UiLang.tr('홈'), last: true);
    if (!await tapText(t, UiLang.tr(label), contains: contains)) return;
    var ok = true;
    for (final s in then) {
      ok = await tapText(t, UiLang.tr(s), contains: true, last: false);
      if (!ok) break;
    }
    await shot(t, '${n}_${label.replaceAll(RegExp(r'[^0-9A-Za-z가-힣]+'), '')}_${UiLang.code}');
  }

  /// 홈 칸은 배지 글자로 누른다(영어 이름은 두 줄로 나뉘어 find.text 가 못 찾는다).
  Future<bool> tile(WidgetTester t, String badge) async {
    await home(t);
    await tapText(t, UiLang.tr('홈'), last: true);
    await top(t);
    return tapText(t, badge, last: false);
  }

  testWidgets('en check', timeout: const Timeout(Duration(minutes: 20)), (t) async {
    await embedInit(standalone: true);
    await UiLang.set('en');
    await t.pumpWidget(embedApp());
    await wait(t, 4000);
    await pastFirstRun(t);

    // 1 언어감각: 목록 → 회차 본문
    if (await tile(t, 'L')) {
      await shot(t, 'en1_sense_list');
      await down(t);
      await shot(t, 'en1b_sense_list_down');
      await top(t);
      if (await tapText(t, UiLang.tr('다음'), last: false)) {
        await shot(t, 'en2_sense_lesson');
        await down(t);
        await shot(t, 'en2b_sense_lesson_down');
      }
    }
    // 2 접사 사전: 목록 → 항목 하나
    if (await tile(t, '-ler')) {
      await shot(t, 'en3_affix_list');
      if (await tapText(t, UiLang.tr('처격'), contains: true, last: false) || await tapText(t, '-de', contains: true, last: false)) {
        await shot(t, 'en4_affix_sheet');
      }
    }
    // 3 커리큘럼
    if (await tile(t, 'TV')) {
      await shot(t, 'en5_curriculum');
      await down(t);
      await shot(t, 'en5b_curriculum_down');
    }
    // 4 글자·소리
    if (await tile(t, 'Çç')) {
      await tapText(t, 'Ç ç', last: false);
      await shot(t, 'en6_letter_sheet');
      await down(t);
      await shot(t, 'en6b_letter_sheet_down');
    }
  });
}
