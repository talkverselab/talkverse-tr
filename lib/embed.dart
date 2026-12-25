import 'services/dialogue_audio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/display_feature_inset.dart';
import 'core/embed_env.dart';
import 'core/l10n.dart';
import 'core/prefs.dart';
import 'core/theme.dart';
import 'data/account.dart';
import 'data/db/app_database.dart';
import 'data/db/seed_loader.dart';
import 'data/purchase.dart';
import 'screens/ui_lang_select_screen.dart';
import 'screens/main_screen.dart';
import 'screens/sync_screen.dart';
import 'services/achievement_service.dart';
import 'services/content_sync.dart';
import 'services/ko_reading.dart';
import 'services/learner_prefs.dart';
import 'services/script_sync.dart';
import 'services/tts_service.dart';
import 'services/usage.dart';

export 'core/embed_env.dart' show embedded;

/// 통합 앱(Talkverse) 연결점 — 2026-11-09 uk 설계(일본어앱 embed.dart 와 같은 구조).
/// 단독 앱 `main()` 도 이 두 함수를 쓴다: `await embedInit(standalone: true)` → `runApp(embedApp())`.
/// 통합 앱: `await embedInit()` → 이 언어 화면을 열 때 `embedApp(onSwitchLanguage: …)`.

late final AppDatabase appDb;
bool _inited = false;

/// 켤 때 할 일의 결과 — null = 하는 중(시작 화면), 끝나면 그림 내려받기 화면을 띄울지.
final ValueNotifier<bool?> _startup = ValueNotifier(null);

/// 기본 자료 넣기가 실패했으면 그 오류 — 첫 화면에서 멈추지 않고 안내·다시 시도 화면을 띄운다(외부 리뷰 12-13).
Object? _seedError;

/// 「다른 언어 배우기」 — 통합 앱이 넘긴 콜백(없으면 메뉴를 안 보인다).
VoidCallback? switchLanguage;

/// 초기화 전부(화면 방향·runApp 제외). 여러 번 불러도 한 번만 한다.
Future<void> embedInit({bool standalone = false}) async {
  if (_inited) return;
  _inited = true;
  embedded = !standalone;
  WidgetsFlutterBinding.ensureInitialized();
  appDb = AppDatabase();
  await KoReadingPrefs.load();
  await UiLang.init(); // 화면 언어(설명 언어) — 번역 묶음은 서버 원고로도 받는다
  await LearnerPrefs.load();
  await AchievementService.instance.load();
  DialogueAudio.instance.load().ignore(); // 회화 녹음 목록(서버) — 없거나 실패하면 기기 음성으로 읽는다
  Usage.init().ignore(); // 화면 열람 기록(환불 규정의 열람률) — 실패해도 앱에는 영향 없음
  Account.load(); // 저장된 로그인 표시 + 뒤에서 토큰 갱신(기다리지 않음)
  // 통합 앱이면 결제 스트림은 공용 결제가 넘겨준다(Purchase.onPurchaseUpdates).
  Purchase.ownStream = standalone;
  // 가격표 = ~/talkverse/PRICING.md(사용자 확정 2026-11-09) — 앱 할인가(30%)·앱 정가.
  Purchase.configure('tr', const [
    Plan('lang_tr_1m', 1),
    Plan('lang_tr_3m', 3),
    Plan('lang_tr_1y', 12),
    Plan('lang_tr_life', 0),
    Plan('all_1y', 12, bundle: true),
    Plan('all_life', 0, bundle: true),
  ]);
  // 시간이 걸리는 일은 기다리지 않는다 — 첫 화면을 먼저 그리고, 끝나면 [_startup] 이 다음 화면으로 넘긴다(2026-12-25, ko 8c71c99 와 같은 틀).
  _startupWork().then((sync) => _startup.value = sync);
}

/// 켤 때 할 일(자료 넣기 · 서버 원고 · 그림 목록)을 함께 한다. 돌려주는 값 = 그림 내려받기 화면을 띄울지.
/// 하나가 실패하거나 느려도 앱은 열린다.
Future<bool> _startupWork() async {
  await ScriptSync.instance.init(); // 기기에 받아 둔 원고부터 읽어 둔다 — 아래 셋이 함께 쓴다

  Future<void> seed() async {
    try {
      await SeedLoader(appDb).seedIfNeeded();
    } catch (e) {
      _seedError = e;
      debugPrint('embedInit: seed failed $e');
    }
  }

  final seeding = seed();

  // 회화 원고는 켤 때마다 무조건 서버 판을 확인해 받는다 — 그림·음성 내려받기(선택·「나중에」)와 따로(일본어앱 빌드 114, 2026-11-18).
  // startupWait 까지만 기다리고 앱을 연다. 받기는 뒤에서 이어지고, 끝나면 단어 표와 회화 목록을 다시 읽는다.
  Future<void> script() async {
    try {
      if (!await ScriptSync.instance.refresh()) return;
      await seeding;
      if (_seedError == null) await SeedLoader(appDb).seedWordsIfChanged(); // 서버에서 절벽 단어표가 바뀌었으면 단어 표를 다시 채운다
    } catch (e) {
      debugPrint('embedInit: word table refresh failed $e'); // 앱에 든 단어 표로 연다
    }
  }

  // 그림(장면 컷·단어 그림) 기기 내려받기: 버전이 다르면 로딩 화면에서 받고 시작(일본어앱 2026-11-04)
  Future<bool> art() async {
    try {
      final v = WidgetsBinding.instance.platformDispatcher.views.first;
      final wide = v.physicalSize.shortestSide / v.devicePixelRatio >= 600;
      // 그림 목록 확인은 6초까지만 기다린다 — 못 받으면 이번에는 묻지 않고 앱을 연다(그림은 볼 때 받아 옴)
      final need = await ContentSync.instance.init(large: wide).timeout(const Duration(seconds: 6), onTimeout: () => false);
      // 이 그림 버전에서 이미 「나중에」를 골랐으면 다시 묻지 않는다
      return need && (await Prefs.getInstance()).getString(SyncScreen.kLater) != ContentSync.instance.wantedVersion;
    } catch (e) {
      debugPrint('embedInit: art list failed $e');
      return false;
    }
  }

  final (_, _, sync) = await (seeding, script().timeout(ScriptSync.startupWait, onTimeout: () {}), art()).wait;
  return sync;
}

/// runApp 에 넘기는 위젯(통합 앱은 이 언어 화면으로). [onSwitchLanguage] 가 있으면 프로필 · 설정에 「다른 언어 배우기」.
/// [onOrientation] = 단독 앱이 화면 방향을 다시 계산할 때(통합 앱은 넘기지 않는다).
Widget embedApp({VoidCallback? onSwitchLanguage, void Function(double shortest)? onOrientation}) {
  switchLanguage = onSwitchLanguage;
  return TurkishUniverseApp(startup: _startup, onOrientation: onOrientation);
}

class TurkishUniverseApp extends StatelessWidget {
  /// 켤 때 할 일의 결과(null = 하는 중).
  final ValueListenable<bool?> startup;
  final void Function(double shortest)? onOrientation;
  const TurkishUniverseApp({super.key, required this.startup, this.onOrientation});

  @override
  Widget build(BuildContext context) {
    // 표시 언어가 바뀌면 key 가 바뀌어 앱 전체가 새로 그려진다 (홈으로 돌아감).
    return ValueListenableBuilder<String>(
      valueListenable: UiLang.notifier,
      builder: (context, lang, _) => MaterialApp(
        key: ValueKey('app-$lang'),
        scaffoldMessengerKey: TtsService.messenger, // 기기에 터키어 음성이 없을 때 안내
        title: tr('터키어유니버스'),
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: ThemeMode.light,
        // 아이폰 Dynamic Type·갤럭시 글자 크기 설정이 커도 타일이 깨지지 않게 1.2배까지만
        builder: (context, child) {
          final mq = MediaQuery.of(context);
          if (onOrientation != null) WidgetsBinding.instance.addPostFrameCallback((_) => onOrientation!(mq.size.shortestSide));
          // 두 화면 기기(듀오)·접는 폰의 가림과 좌우 시스템 여백 — 모든 화면 공통 여백(외부 리뷰 12-13, vi 와 같은 틀)
          return DisplayFeatureInset(
            // 여백을 뺀 MediaQuery 를 다시 읽어 글자 크기 한도만 더한다(바깥 mq 로 덮어쓰지 않게)
            child: Builder(builder: (c) {
              final m = MediaQuery.of(c);
              return MediaQuery(
                data: m.copyWith(textScaler: m.textScaler.clamp(maxScaleFactor: 1.2)),
                child: child ?? const SizedBox.shrink(),
              );
            }),
          );
        },
        home: ValueListenableBuilder<bool?>(
          valueListenable: startup,
          builder: (_, sync, _) => sync == null
              ? const StartingScreen()
              : _seedError != null
                  ? const _SeedError()
                  : sync && !SyncScreen.passed
                      ? const SyncScreen(next: _FirstLang())
                      : const _FirstLang(),
        ),
      ),
    );
  }
}

/// 켤 때 할 일을 하는 동안 바로 보이는 첫 화면. 화면 언어를 아직 모를 때도 쓰므로 글자는 언어 이름(튀르키예어)만.
class StartingScreen extends StatelessWidget {
  const StartingScreen({super.key});

  @override
  Widget build(BuildContext context) => const Directionality(
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: AppColors.washi,
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('Türkçe', locale: Locale('tr'), style: TextStyle(fontSize: 40, fontWeight: FontWeight.w800, color: AppColors.sumi, decoration: TextDecoration.none)),
              SizedBox(height: 24),
              SizedBox(width: 28, height: 28, child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.muted)),
            ]),
          ),
        ),
      );
}

/// 처음 켰을 때 한 번 화면 언어를 고르게 하고 홈으로(사용자 2026-12-03, 베트남어앱과 같게). 이미 고른 사람은 바로 홈.
class _FirstLang extends StatefulWidget {
  const _FirstLang();

  @override
  State<_FirstLang> createState() => _FirstLangState();
}

class _FirstLangState extends State<_FirstLang> {
  @override
  Widget build(BuildContext context) => UiLang.chosen ? const MainScreen() : UiLangSelectScreen(onDone: () => setState(() {}));
}

/// 기본 자료를 넣지 못했을 때 — 멈춘 화면 대신 안내와 다시 시도.
class _SeedError extends StatefulWidget {
  const _SeedError();

  @override
  State<_SeedError> createState() => _SeedErrorState();
}

class _SeedErrorState extends State<_SeedError> {
  bool _busy = false;

  Future<void> _retry() async {
    setState(() => _busy = true);
    try {
      await SeedLoader(appDb).seedIfNeeded();
      _seedError = null;
      if (mounted) Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const _FirstLang()));
    } catch (e) {
      _seedError = e;
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.error_outline, size: 44, color: AppColors.muted),
                const SizedBox(height: 14),
                Text(tr('학습 자료를 준비하지 못했어요. 저장 공간을 확인한 뒤 다시 시도해 주세요.'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, height: 1.5)),
                const SizedBox(height: 18),
                FilledButton(onPressed: _busy ? null : _retry, child: Text(tr('다시 시도'))),
              ]),
            ),
          ),
        ),
      );
}
