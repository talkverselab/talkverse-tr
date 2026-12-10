import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:turkish_universe/services/tr_phonetics.dart';

/// 입 단면 그림이 실제로 그려지는지(빈 칸이 아닌지) 본다 — 2026-12-10 sh_laminal 이 0점으로 그려져 ç·c·j·ş 칸이 비었다.
void main() {
  for (final n in trSagittal.values.toSet()) {
    testWidgets('입 단면 $n 그려짐', (t) async {
      final key = GlobalKey();
      final s = File('assets/images/sagittal/$n.svg').readAsStringSync();
      await t.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: RepaintBoundary(
            key: key,
            child: SizedBox(width: 170, height: 240, child: SvgPicture.string(s, fit: BoxFit.contain)),
          ),
        ),
      ));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await t.pump();
      final count = await t.runAsync(() async {
        final b = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final im = await b.toImage();
        final bd = (await im.toByteData(format: ui.ImageByteFormat.rawRgba))!;
        var c = 0;
        for (var i = 3; i < bd.lengthInBytes; i += 4) {
          if (bd.getUint8(i) > 0) c++;
        }
        return c;
      });
      expect(count, greaterThan(10000), reason: n);
    });
  }
}
