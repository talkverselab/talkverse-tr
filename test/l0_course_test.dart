import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkish_universe/screens/l0_course_screen.dart';

void main() {
  test('L0 자주 쓰는 문장 — 220문장, 하루 20문장 11일, 독음·뜻이 모두 있다', () {
    final all = L0Data.parse(File('assets/data/sentences/tr_l0_sentences.json').readAsStringSync());
    expect(all.length, 220);
    expect(L0Data.dayCount(all.length), 11);
    expect(all.map((x) => x.id).toSet().length, all.length);
    expect(all.every((x) => x.tl.isNotEmpty && x.rd.isNotEmpty && x.ko.isNotEmpty), isTrue);
    expect(L0Data.ofDay(all, 1).first.tl, 'Evet.');
    expect(L0Data.ofDay(all, 11).length, 20);
    expect(L0Data.before(all, 3).length, 40);
  });
  test('칭찬 문구 — 낮아도 꾸짖지 않는다', () {
    expect(L0Data.praise(10), contains('괜찮아요'));
    expect(L0Data.praise(90), contains('대단해요'));
  });
  testWidgets('목록 300폭 — 11일이 보이고 넘침 없음', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.binding.setSurfaceSize(const Size(300, 800));
    await t.runAsync(() async {
      await t.pumpWidget(const MaterialApp(home: L0CourseScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await t.pump();
    expect(find.byKey(const ValueKey('l0-day-1')), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
