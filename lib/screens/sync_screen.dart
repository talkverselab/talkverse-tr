import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../services/content_sync.dart';
import '../widgets/tr_decor.dart';

/// 시작 로딩 화면 — 그림(장면 컷·단어 그림)을 기기에 내려받는 동안 진행률을 보이고, 끝나면 홈으로.
/// 처음에는 용량만 보이고 「받기」를 눌러야 받는다. 「나중에」 = 받기를 멈추고 앱을 연다(그림은 볼 때 받아 옴, 외부 리뷰 12-13).
class SyncScreen extends StatefulWidget {
  final Widget next;
  const SyncScreen({super.key, required this.next});

  /// 한 번 지나갔으면 다시 보이지 않는다 — 화면 언어를 바꾸면 MaterialApp 이 새로 그려져 이 화면이 또 나왔다(NOTICES 12-10 00:55).
  static bool passed = false;

  /// 「나중에」를 고른 그림 버전 — 같은 버전이면 다음에 켤 때 이 화면을 다시 띄우지 않는다(그림은 볼 때마다 받아 옴).
  static const kLater = 'art_sync_later_version';

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

class _SyncScreenState extends State<SyncScreen> {
  bool _left = false;
  bool _started = false; // 묻지 않고 받지 않는다 — 용량을 먼저 보이고 「받기」를 눌렀을 때 시작(외부 리뷰 12-13, 모바일 데이터 보호)

  void _start() {
    setState(() => _started = true);
    ContentSync.instance.download().then((_) {
      if (mounted && !_left) _go();
    });
  }

  /// 「나중에」 — 받던 것도 정말 멈춘다.
  Future<void> _later() async {
    ContentSync.instance.cancel();
    final v = ContentSync.instance.wantedVersion;
    if (v != null) await (await Prefs.getInstance()).setString(SyncScreen.kLater, v);
    if (mounted) _go();
  }

  void _go() {
    if (_left) return;
    _left = true;
    SyncScreen.passed = true;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, _, _) => widget.next,
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      transitionDuration: const Duration(milliseconds: 350),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final (n, mb) = ContentSync.instance.estimate;
    return Scaffold(
      backgroundColor: AppColors.washi,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: ValueListenableBuilder<SyncProgress>(
                valueListenable: ContentSync.instance.progress,
                builder: (context, p, _) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Center(child: GradText(tr('터키어유니버스'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900))),
                  const SizedBox(height: 28),
                  Text(_started ? tr('그림을 내려받는 중') : tr('그림 내려받기'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                  const SizedBox(height: 8),
                  Text(
                    _started ? tr('처음 한 번만 그림을 내려받습니다. 다음부터는 바로 열립니다.') : tr('장면 그림과 낱말 그림을 미리 받아 두면 빠르고 데이터 없이도 보입니다. 모바일 데이터라면 Wi-Fi 에서 받는 것을 권합니다.'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, color: AppColors.sumiLight, height: 1.5),
                  ),
                  const SizedBox(height: 22),
                  if (_started) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(value: p.total == 0 ? null : p.ratio, minHeight: 10, backgroundColor: AppColors.washiDeep, color: AppColors.beni),
                    ),
                    const SizedBox(height: 10),
                  ],
                  Text('${_started ? '${p.done} / ${p.total}   ·   ' : ''}${trf('그림 {0}장 · 약 {1}MB', [n, mb])}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  const SizedBox(height: 28),
                  if (!_started) ...[
                    FilledButton(
                      key: const ValueKey('sync-start'),
                      onPressed: _start,
                      style: FilledButton.styleFrom(backgroundColor: AppColors.beni, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
                      child: Text(trf('받기 (약 {0}MB)', [mb]), style: const TextStyle(fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(height: 10),
                  ],
                  OutlinedButton(
                    key: const ValueKey('sync-later'),
                    onPressed: _later,
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.sumi, side: const BorderSide(color: AppColors.line), shape: const StadiumBorder()),
                    child: Text(_started ? tr('나중에 — 멈추고 앱 먼저 열기') : tr('나중에 — 그림은 볼 때 받기'), style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
