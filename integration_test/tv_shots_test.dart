// 토크버스 필수 회화 확인 컷(12-14) — 회화 목록 맨 위 「★ 필수」 줄과 묶음 목록.
// 실행: python3 tools/pane_shots.py <UDID> <출력폴더> integration_test/tv_shots_test.dart (helpers = review_shots_test.dart 와 같음)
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

  testWidgets('tv shots', timeout: const Timeout(Duration(minutes: 10)), (t) async {
    await embedInit(standalone: true);
    for (final lang in ['ko', 'en']) {
      await UiLang.set(lang);
      await t.pumpWidget(embedApp());
      await wait(t, 4000);
      await pastFirstRun(t);
      await home(t);
      await tapText(t, UiLang.tr('홈'), last: true);
      if (!await tapText(t, UiLang.tr('회화'))) continue;
      await top(t);
      await shot(t, 'tv1_회화목록_$lang');
      if (await tapText(t, UiLang.tr('토크버스 필수 회화'), last: false)) await shot(t, 'tv2_필수묶음_$lang');
      await home(t);
    }
  });
}
