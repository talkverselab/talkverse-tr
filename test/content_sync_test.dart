import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkish_universe/core/l10n.dart';
import 'package:turkish_universe/core/prefs.dart';
import 'package:turkish_universe/screens/sync_screen.dart';
import 'package:turkish_universe/services/content_sync.dart';

/// 그림 내려받기 — 묻기 전에는 받지 않고, 멈추면 정말 멈추고, 멈춘 직후 다시 눌러도 새로 받는다(2026-12-25).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  HttpOverrides.global = null; // 시험 서버(127.0.0.1)에 진짜로 연결한다
  final sync = ContentSync.instance;
  late Directory dir;
  late HttpServer server;
  late Completer<void> gate; // 닫혀 있으면 서버가 답을 미룬다
  var hits = 0;
  final wanted = {for (var i = 0; i < 30; i++) 'tr/512/$i.webp': '0'};

  setUp(() async {
    SharedPreferences.setMockInitialValues({'tr_app_lang': 'ko'});
    dir = Directory.systemTemp.createTempSync('tr_sync');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    await UiLang.init();
    gate = Completer()..complete();
    hits = 0;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((r) async {
      hits++;
      await gate.future;
      try {
        r.response.write('x');
        await r.response.close();
      } catch (_) {}
    });
    sync.setForTest(dir: dir, base: 'http://127.0.0.1:${server.port}', wanted: wanted);
  });
  tearDown(() async {
    if (!gate.isCompleted) gate.complete();
    await server.close(force: true);
    dir.deleteSync(recursive: true);
  });

  test('남은 개수·크기 — 받은 것은 빠진다', () async {
    expect(sync.remaining, (pics: 30, mb: 1));
    await sync.download();
    expect(sync.remaining, (pics: 0, mb: 0));
    expect(sync.progress.value.phase, 'done');
    expect(sync.localFile('tr/512/3.webp'), isNotNull);
  });

  test('멈추면 바로 멈추고, 멈춘 직후 다시 누르면 새로 받는다', () async {
    gate = Completer();
    final first = sync.download();
    while (hits < 6) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    await sync.later();
    expect((await Prefs.getInstance()).getString('art_sync_later_version'), 'test');
    gate.complete();
    final again = sync.download(); // 앞의 것이 정리되기 전에 누른다
    await first.timeout(const Duration(seconds: 3));
    await again.timeout(const Duration(seconds: 5));
    expect(sync.remaining.pics, 0);
  });

  test('다시 눌렀다가 곧바로 또 멈추면 받지 않는다', () async {
    gate = Completer();
    final first = sync.download();
    while (hits < 6) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    sync.cancel();
    final again = sync.download();
    sync.cancel();
    gate.complete();
    await first;
    await again;
    expect(hits, lessThanOrEqualTo(12));
    expect(sync.remaining.pics, greaterThan(20));
  });

  testWidgets('켤 때 화면: 누르기 전에는 받지 않고, 「나중에」면 앱이 열린다 — 작은 화면에서도 넘치지 않는다', (t) async {
    t.view.physicalSize = const Size(320, 568);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    SyncScreen.passed = false;
    await t.pumpWidget(const MaterialApp(home: SyncScreen(next: Scaffold(body: SizedBox(key: ValueKey('app'))))));
    await t.pump();
    expect(find.text('그림 30장 · 약 1MB'), findsOneWidget);
    expect(find.text('프로필의 설정에서 언제든 받을 수 있어요.'), findsOneWidget);
    expect(hits, 0);
    await t.ensureVisible(find.byKey(const ValueKey('sync-later')));
    await t.tap(find.byKey(const ValueKey('sync-later')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('app')), findsOneWidget);
    expect(SyncScreen.passed, isTrue);
    expect(hits, 0);
  });
}
