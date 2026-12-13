import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkish_universe/core/prefs.dart';
import 'package:turkish_universe/screens/l0_course_screen.dart';
import 'package:turkish_universe/widgets/l0_map.dart';

List<L0Item> _sentences() => L0Data.parse(File('assets/data/sentences/tr_l0_sentences.json').readAsStringSync());
List<L0Bundle> _table() => L0Data.parseBundles(File('assets/data/sentences/tr_l0_bundles.json').readAsStringSync());
List<L0Place> _places() => L0Place.parse(File('assets/data/map_places.json').readAsStringSync());

void main() {
  test('L0 자주 쓰는 문장 — 220문장, 독음·뜻이 모두 있다', () {
    final all = _sentences();
    expect(all.length, 220);
    expect(all.map((x) => x.id).toSet().length, all.length);
    expect(all.every((x) => x.tl.isNotEmpty && x.rd.isNotEmpty && x.ko.isNotEmpty), isTrue);
    expect(all.first.tl, 'Evet.');
  });

  test('상황 묶음 표 — 220문장을 한 번씩, 12문장 안팎 17~19묶음, 장소는 지도에 있는 것', () {
    final all = _sentences();
    final table = _table();
    final places = _places();
    expect(table.length, inInclusiveRange(17, 19));
    final ids = [for (final b in table) ...b.ids];
    expect(ids.length, 220);
    expect(ids.toSet(), all.map((x) => x.id).toSet());
    expect(table.map((b) => b.id).toSet().length, table.length);
    for (final b in table) {
      expect(b.ids.length, inInclusiveRange(10, 14), reason: b.id);
      expect(b.title, isNotEmpty);
    }
    final placeIds = places.map((p) => p.id).toSet();
    expect(table.every((b) => placeIds.contains(b.place)), isTrue);
    expect(table.map((b) => b.place).toSet(), placeIds, reason: '장소마다 묶음이 하나 이상');
  });

  test('장소 — ko 와 같은 id·자리(x·y·ix·iy), 이름·묶음 이름은 번역 뽑기 목록에 있다', () {
    final ko = jsonDecode(File('${Platform.environment['HOME']}/talkverse/ko/assets/data/map_places.json').existsSync()
        ? File('${Platform.environment['HOME']}/talkverse/ko/assets/data/map_places.json').readAsStringSync()
        : File('assets/data/map_places.json').readAsStringSync()) as Map<String, dynamic>;
    final mine = jsonDecode(File('assets/data/map_places.json').readAsStringSync()) as Map<String, dynamic>;
    String key(Map<String, dynamic> p) => '${p['id']} ${p['x']} ${p['y']} ${p['ix']} ${p['iy']}';
    expect([for (final p in (mine['places'] as List).cast<Map<String, dynamic>>()) key(p)],
        [for (final p in (ko['places'] as List).cast<Map<String, dynamic>>()) key(p)]);
    for (final p in _places()) {
      expect(l0MapStrings, contains(p.name));
    }
    for (final b in _table()) {
      expect(l0MapStrings, contains(b.title));
    }
  });

  test('arrange — 묶음 차례로 늘어놓고, 없는 문장 번호는 건너뛰고, 표에 없는 문장은 맨 뒤 묶음에', () {
    final all = _sentences();
    final out = L0Data.arrange(all, _table());
    expect(out.length, 220);
    expect(L0Data.count, _table().length);
    expect(L0Data.newOf(out, 1).map((x) => x.id), _table().first.ids);
    expect(L0Data.reviewOf(out, 1), isEmpty);
    expect(L0Data.reviewOf(out, 3).length, L0Data.newOf(out, 1).length + L0Data.newOf(out, 2).length);
    // 서버 원고와 어긋날 때: 표의 s001 이 없고, 표에 없는 s999 가 있다
    final odd = [...all.where((x) => x.id != 's001'), const L0Item('s999', 'Yeni.', 'yeni', '새로.')];
    final out2 = L0Data.arrange(odd, _table());
    expect(out2.length, 220);
    expect(L0Data.bundles.first.ids, isNot(contains('s001')));
    expect(L0Data.bundles.last.ids.last, 's999');
    // 표가 없으면 12개씩
    final out3 = L0Data.arrange(all, const []);
    expect(out3.length, 220);
    expect(L0Data.count, 19);
    expect(L0Data.titleOf(1), isNotEmpty);
  });

  test('옛 하루 진도 → 묶음 진도(한 번만, 되풀이해도 같다)', () async {
    SharedPreferences.setMockInitialValues({});
    final all = _sentences();
    final table = _table();
    final p = await Prefs.getInstance();
    await p.setStringList('l0_days_done', ['1', '2']); // 옛 1·2일차 = s001~s040
    await L0Data.migrate(all, table);
    final done = await L0Data.doneBundles();
    final expected = {
      for (final b in table)
        if (b.ids.every((id) => int.parse(id.substring(1)) <= 40)) b.id,
    };
    expect(expected, isNotEmpty);
    expect(done, expected);
    // 다시 불러도 같고, 옮긴 뒤 옛 기록이 바뀌어도 다시 옮기지 않는다
    await L0Data.migrate(all, table);
    await p.setStringList('l0_days_done', ['1', '2', '3', '4', '5', '6', '7', '8', '9', '10', '11']);
    await L0Data.migrate(all, table);
    expect(await L0Data.doneBundles(), expected);
    // 옛 기록이 없으면 아무것도 끝내지 않는다
    SharedPreferences.setMockInitialValues({});
    await L0Data.migrate(all, table);
    expect(await L0Data.doneBundles(), isEmpty);
  });

  test('칭찬 문구 — 낮아도 꾸짖지 않는다', () {
    expect(L0Data.praise(10), contains('괜찮아요'));
    expect(L0Data.praise(90), contains('대단해요'));
  });

  testWidgets('첫 화면 320폭 — 지도에 장소 핀 10개, 묶음 목록, 넘침 없음, 핀을 누르면 그 장소 묶음', (t) async {
    SharedPreferences.setMockInitialValues({});
    L0Data.clear();
    await t.binding.setSurfaceSize(const Size(320, 800));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.runAsync(() async {
      await t.pumpWidget(const MaterialApp(home: L0CourseScreen()));
      for (var i = 0; i < 30 && find.byKey(const ValueKey('l0-bundle-1')).evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        await t.pump();
      }
    });
    await t.pump();
    expect(find.byKey(const ValueKey('l0-bundle-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('l0-map')), findsOneWidget);
    for (final p in _places()) {
      expect(find.byKey(ValueKey('l0-pin-${p.id}')), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('l0-bundle-1')), findsOneWidget);
    expect(find.text('1/2'), findsNothing);
    expect(find.text('0/2'), findsWidgets);
    expect(t.takeException(), isNull);
    await t.ensureVisible(find.byKey(const ValueKey('l0-pin-hospital')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('l0-pin-hospital')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('l0-bundle-12-sheet')), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  // 핀 44pt 이상·이름표가 서로·핀과 겹치지 않고 지도 안에 다 들어간다(외부 리뷰 12-13) — 좁은 폰·듀오 한 쪽·듀오 두 쪽, 긴 이름, 큰 글자.
  for (final (w, scale) in const [(288.0, 1.0), (288.0, 1.3), (360.0, 1.0), (540.0, 1.0), (540.0, 1.3), (1114.0, 1.0)]) {
    for (final image in const [false, true]) {
      testWidgets('지도 폭 $w · 글자 $scale배 · ${image ? '그림' : '코드'} 지도 — 핀 44 이상, 이름표 겹침·잘림 없음', (t) async {
        await t.binding.setSurfaceSize(Size(w, 1400));
        addTearDown(() => t.binding.setSurfaceSize(null));
        const long = ['Haus', 'Convenience store', 'Café', 'Bürogebäude', 'Grundschule', 'Estação de metrô', 'Restaurante', 'Krankenhaus', 'Stadtpark', 'Bushaltestelle'];
        final places = [for (final (i, p) in _places().indexed) L0Place(p.id, long[i], p.emoji, p.x, p.y, p.ix, p.iy)];
        await t.pumpWidget(MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(size: Size(w, 1400), textScaler: TextScaler.linear(scale)),
            child: Scaffold(
              body: ListView(children: [
                L0PlaceMap(
                  places: places,
                  image: image,
                  done: const {'home': 1},
                  total: {for (final p in places) p.id: 2},
                  onTap: (_) {},
                ),
              ]),
            ),
          ),
        ));
        await t.pump();
        expect(t.takeException(), isNull);
        final rects = <String, Rect>{};
        for (final p in places) {
          final pin = t.getRect(find.byKey(ValueKey('l0-pin-${p.id}')));
          expect(pin.width, greaterThanOrEqualTo(44), reason: p.id);
          expect(pin.height, greaterThanOrEqualTo(44), reason: p.id);
          rects['pin ${p.id}'] = pin;
          rects['label ${p.id}'] = t.getRect(find.byKey(ValueKey('l0-pin-label-${p.id}')));
          // 이름표 글자가 칸 안에 다 들어간다(줄임표·잘림 없음)
          final para = t.renderObject<RenderParagraph>(find.descendant(of: find.byKey(ValueKey('l0-pin-label-${p.id}')), matching: find.byType(RichText)));
          expect(para.didExceedMaxLines, isFalse);
          expect(para.size.width, lessThanOrEqualTo(rects['label ${p.id}']!.width));
        }
        final keys = rects.keys.toList();
        for (var i = 0; i < keys.length; i++) {
          for (var j = i + 1; j < keys.length; j++) {
            expect(rects[keys[i]]!.intersect(rects[keys[j]]!).isEmpty || rects[keys[i]]!.intersect(rects[keys[j]]!).width <= 0 || rects[keys[i]]!.intersect(rects[keys[j]]!).height <= 0, isTrue,
                reason: '${keys[i]} ↔ ${keys[j]}');
          }
        }
        // 지도 칸 안에 다 들어간다
        final map = t.getRect(find.byKey(const ValueKey('l0-map-canvas')));
        for (final r in rects.values) {
          expect(r.left >= map.left - 0.5 && r.right <= map.right + 0.5 && r.top >= map.top - 0.5 && r.bottom <= map.bottom + 0.5, isTrue, reason: '$r / $map');
        }
      });
    }
  }
}
