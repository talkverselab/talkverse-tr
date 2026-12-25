import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkish_universe/data/db/seed_loader.dart';
import 'package:turkish_universe/embed.dart';
import 'package:turkish_universe/screens/ui_lang_select_screen.dart';
import 'package:turkish_universe/services/script_sync.dart';

/// 답이 오지 않는 서버 — 연결이 끝나지 않는다.
class _Hang extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _HangClient();
}

class _HangClient implements HttpClient {
  @override
  Future<HttpClientRequest> getUrl(Uri url) => Completer<HttpClientRequest>().future;
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) => Completer<HttpClientRequest>().future;
  @override
  dynamic noSuchMethod(Invocation i) => null;
}

/// 켤 때 첫 화면을 바로 그리는지(2026-12-25). 통합 앱 방식(embedded)으로 처음 설치 + 답 없는 서버를 흉내 낸다.
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final dir = Directory.systemTemp.createTempSync('tr_startup');
  final asked = <String>[];

  setUpAll(() {
    HttpOverrides.global = _Hang();
    SharedPreferences.setMockInitialValues({});
    final m = binding.defaultBinaryMessenger;
    m.setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (_) async => dir.path);
    // 통합 앱에서는 자료가 packages/turkish_universe/ 아래에 있다 — 그 이름으로 물으면 이 저장소 파일을 준다
    m.setMockMessageHandler('flutter/assets', (msg) async {
      final key = Uri.decodeFull(String.fromCharCodes(msg!.buffer.asUint8List(msg.offsetInBytes, msg.lengthInBytes)));
      asked.add(key);
      final f = File(key.replaceFirst('packages/turkish_universe/', ''));
      return f.existsSync() ? ByteData.sublistView(f.readAsBytesSync()) : null;
    });
  });
  tearDownAll(() {
    HttpOverrides.global = null;
    dir.deleteSync(recursive: true);
  });

  testWidgets('설정을 읽기 전 첫 화면은 아무 준비 없이 그려진다', (t) async {
    await t.pumpWidget(const StartingScreen());
    expect(find.text('Türkçe'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('통합 앱: 서버가 답하지 않아도 첫 화면이 바로 나오고, 자료를 넣은 뒤 다음 화면으로 간다', (t) async {
    await t.runAsync(() async {
      final sw = Stopwatch()..start();
      await embedInit();
      expect(sw.elapsed, lessThan(const Duration(seconds: 2)));
      expect(embedded, isTrue);
      await t.pumpWidget(embedApp());
      expect(find.byType(StartingScreen), findsOneWidget);
      expect(find.byType(UiLangSelectScreen), findsNothing);

      while (find.byType(StartingScreen).evaluate().isNotEmpty && sw.elapsed < const Duration(seconds: 12)) {
        await Future<void>.delayed(const Duration(milliseconds: 100));
        await t.pump();
      }
      debugPrint('다음 화면까지 ${sw.elapsedMilliseconds}ms');
      expect(find.byType(UiLangSelectScreen), findsOneWidget); // 처음 켠 사람 = 화면 언어 고르기
      expect(sw.elapsed, lessThan(const Duration(seconds: 9))); // 가장 오래 기다리는 것 = 그림 목록 6초
      expect(await SeedLoader(appDb).wordCount(), greaterThan(1000));
      expect(await SeedLoader(appDb).turnCount(), greaterThan(0));
      expect(asked.where((k) => k.startsWith('packages/turkish_universe/assets/')), isNotEmpty);
      await appDb.close();
    });
  });

  test('서버 원고는 3초까지만 기다린다', () => expect(ScriptSync.startupWait, const Duration(seconds: 3)));
}
