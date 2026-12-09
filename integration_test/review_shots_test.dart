// 심사 리뷰용 화면 찍기(uk 12-08) — 실제 앱을 화면마다 열고 'SHOT:<이름>' 을 찍는다.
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

  testWidgets('review shots', timeout: const Timeout(Duration(minutes: 25)), (t) async {
    await embedInit(standalone: true);
    await UiLang.set('ko');
    await t.pumpWidget(embedApp());
    await wait(t, 4000);

    await shot(t, '01_첫화면_ko');
    await pastFirstRun(t);
    await shot(t, '01b_홈_ko');
    await tapText(t, '진행');
    await shot(t, '02_진행탭_ko');
    await tapText(t, '프로필');
    await shot(t, '03_프로필탭_ko');
    await home(t);
    await tapText(t, '홈');

    await menu(t, '04', 'L0 자주 쓰는 문장');
    await menu(t, '05', '토크버스 커리큘럼');
    await menu(t, '06', '회화');
    await menu(t, '07', '회화', then: ['문화', '프로필 사진을 보지 마']); // 옛 회화(녹음 있음, 무료)
    await menu(t, '08', '회화', then: ['서바이벌', '「네」만 했을 뿐인데']); // 12-03 새 회화(무료)
    await menu(t, '09', '절벽 단어');
    await menu(t, '10', '단어 카드');
    await menu(t, '11', '알파벳과 발음');
    await menu(t, '12', '언어감각 익히기');
    await menu(t, '13', '문법');
    await menu(t, '14', '접사');
    await menu(t, '16', '문장 말하기');
    await menu(t, '17', '에피소드');

    await home(t);
    await tapText(t, '프로필');
    await tapText(t, '설정', last: false);
    await shot(t, '18_설정_ko');
    await home(t);
    await tapText(t, '프로필');
    if (await tapText(t, '언어 / Language')) {
      await shot(t, '19_화면언어고르기_ko');
      await pastFirstRun(t); // 「OK · 한국어」로 닫기(home() 으로는 안 닫힘)
    }
    await home(t);
    await tapText(t, '프로필');
    await top(t);
    if (await tapText(t, '1개월 · 3개월 · 1년 · 평생', contains: true)) {
      await shot(t, '20_이용권_ko');
      await down(t);
      await shot(t, '20b_이용권아래_ko');
    }
    await home(t);
    await tapText(t, '프로필');
    await top(t);
    if (await tapText(t, 'Talkverse 계정 하나로', contains: true)) await shot(t, '21_로그인_ko');
    // 잠긴 편: 이용권 없이 유료 편을 누름
    await home(t);
    await tapText(t, '홈');
    if (await tapText(t, '회화') && await tapText(t, '초보')) {
      if (await tapText(t, '문화', last: true)) {
        await shot(t, '22_회화목록_잠긴편_ko');
        if (await tapText(t, '내 뒤에 150명')) await shot(t, '23_잠긴편_ko');
      }
    }

    // 영어 화면
    await home(t);
    await UiLang.set('en');
    await t.pumpWidget(embedApp());
    await wait(t, 4000);
    await pastFirstRun(t);
    await home(t);
    await shot(t, '31_첫화면_en');
    await menu(t, '32', '회화');
    await menu(t, '33', '회화', then: ['문화', '프로필 사진을 보지 마']);
    await menu(t, '34', '절벽 단어');
    await home(t);
    await tapText(t, UiLang.tr('프로필'));
    if (await tapText(t, UiLang.tr('1개월 · 3개월 · 1년 · 평생'), contains: true)) {
      await shot(t, '35_이용권_en');
      await down(t);
      await shot(t, '35b_이용권아래_en');
    }
    await home(t);
    await tapText(t, UiLang.tr('프로필'));
    await top(t);
    if (await tapText(t, UiLang.tr('Talkverse 계정 하나로 모든 앱에서 (선택)'), contains: true)) await shot(t, '39_로그인_en');
    await menu(t, '36', '단어 카드');
    await menu(t, '37', '문법');
    await menu(t, '38', 'L0 자주 쓰는 문장');
    await UiLang.set('ko');
  });
}
