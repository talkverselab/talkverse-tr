// 「💡 메모」「✎ 메모」 — 앞에 표시가 붙어도 메모 번역 그대로 나오는지, 회화 메모 전부를 실제 tr() 로 돌린다.
// 「💡 son bir şans = 마지막 기회」가 「{0}회」 틀에 먼저 걸려 깨지던 것(uk 12-26).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkish_universe/core/l10n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('회화 메모 전부 — 화면 언어 21개', () async {
    final han = RegExp('[가-힣]');
    final notes = <String>{};
    void walk(Object? o) {
      if (o is Map) {
        if (o['note'] is String && han.hasMatch(o['note'] as String)) notes.add(o['note'] as String);
        o.values.forEach(walk);
      } else if (o is List) {
        o.forEach(walk);
      }
    }

    for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json'))) {
      walk(json.decode(f.readAsStringSync()));
    }
    expect(notes.length, greaterThan(2000));

    // 뜻풀이 묶음은 앱이 서버에서 받아 두는 파일이라, 원고로 같은 꼴을 만들어 앱 자료 폴더에 둔다
    final dir = Directory.systemTemp.createTempSync('memo');
    addTearDown(() => dir.deleteSync(recursive: true));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    SharedPreferences.setMockInitialValues({});
    await UiLang.init();
    final bad = <String>[];
    final langs = Directory('data/i18n/content_tr').listSync().whereType<Directory>().map((d) => d.path.split('/').last).toList();
    expect(langs.length, 21);
    for (final l in langs) {
      final s = <String, dynamic>{
        for (final a in ['dialogues']) ...json.decode(File('data/i18n/content_tr/$l/$a.json').readAsStringSync()) as Map<String, dynamic>,
      };
      File('${dir.path}/tr_i18n_content_$l.json').writeAsStringSync(json.encode({'s': s, 'c': {}}));
      await UiLang.set(l);
      for (final n in notes) {
        final t = tr(n);
        if (han.hasMatch(t)) bad.add('$l 번역 없음: $n');
        for (final p in ['💡 ', '✎ ']) {
          if (tr('$p$n') != '$p$t') bad.add('$l $p$n → ${tr('$p$n')}');
        }
      }
    }
    await UiLang.set('ko');
    expect(bad.length, 0, reason: bad.take(20).join('\n'));
  });
}
