import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkish_universe/screens/alphabet_screen.dart';
import 'package:turkish_universe/services/tr_phonetics.dart';

void main() {
  test('입 단면 그림 — 표의 그림 파일이 모두 있고, 표의 글자는 알파벳에 있음', () {
    final letters = {for (final l in trLetters) l.lower};
    trSagittal.forEach((k, v) {
      expect(letters, contains(k));
      expect(File('assets/images/sagittal/$v.svg').existsSync(), isTrue, reason: v);
    });
  });

  for (final size in const [Size(320, 700), Size(900, 1200)]) {
    testWidgets('알파벳과 발음 ${size.width.toInt()}폭 — 글자 띠에서 고르면 아래 설명이 바뀜', (t) async {
      SharedPreferences.setMockInitialValues({});
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(const MaterialApp(home: AlphabetScreen()));
      await t.pump();
      expect(find.byKey(const ValueKey('letter-strip')), findsOneWidget);
      expect(find.byKey(const ValueKey('sound-a')), findsOneWidget);
      expect(find.byKey(const ValueKey('sagittal-a_vowel')), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('letter-b')));
      await t.pump();
      expect(find.byKey(const ValueKey('sound-b')), findsOneWidget);
      expect(find.byKey(const ValueKey('sagittal-b')), findsOneWidget);
      expect(find.text('bir'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
