import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import '../services/content_sync.dart';
import '../widgets/tr_decor.dart';

/// 그림 내려받기 화면 — 먼저 개수·크기를 보이고 묻는다. 「받기」를 누르기 전에는 받지 않는다(외부 리뷰 12-13, 모바일 데이터 보호).
/// 「나중에」·「멈추기」 = 정말 멈춘다. 같은 그림 버전은 켤 때 다시 묻지 않고, 이어 받기는 프로필 → 설정(사용자 12-25).
/// [next] 가 있으면 켤 때 화면(끝나면 next 로), 없으면 설정에서 연 화면.
class SyncScreen extends StatefulWidget {
  final Widget? next;
  const SyncScreen({super.key, this.next});

  /// 한 번 지나갔으면 다시 보이지 않는다 — 화면 언어를 바꾸면 MaterialApp 이 새로 그려져 이 화면이 또 나왔다(NOTICES 12-10 00:55).
  static bool passed = false;

  @override
  State<SyncScreen> createState() => _SyncScreenState();
}

enum _Step { checking, offline, ask, loading, failed, done }

class _SyncScreenState extends State<SyncScreen> {
  final _sync = ContentSync.instance;
  bool _left = false;
  int _turn = 0; // 「받기」를 누른 횟수 — 멈춘 뒤 다시 눌렀을 때 앞의 받기가 끝난 것을 새 것이 끝난 것으로 보지 않게
  bool get _fromSettings => widget.next == null;
  late _Step _step = _fromSettings ? _Step.checking : _Step.ask;

  @override
  void initState() {
    super.initState();
    if (_fromSettings) _check();
  }

  @override
  void dispose() {
    _sync.cancel(); // 뒤로 가기로 나가도 뒤에서 몰래 받지 않는다
    super.dispose();
  }

  Future<void> _check() async {
    if (_step != _Step.checking) setState(() => _step = _Step.checking);
    final ok = await _sync.check();
    if (!mounted) return;
    setState(() => _step = !ok
        ? _Step.offline
        : _sync.remaining.pics == 0
            ? _Step.done
            : _Step.ask);
  }

  Future<void> _start() async {
    final turn = ++_turn;
    setState(() => _step = _Step.loading);
    await _sync.download();
    if (!mounted || _left || turn != _turn || _step != _Step.loading) return;
    if (_sync.remaining.pics > 0) {
      setState(() => _step = _Step.failed);
    } else if (_fromSettings) {
      setState(() => _step = _Step.done);
    } else {
      _go();
    }
  }

  /// 「나중에」·「멈추기」 — 받던 것도 정말 멈춘다. 설정에서는 묻는 화면으로 돌아간다.
  Future<void> _later() async {
    if (_fromSettings) setState(() => _step = _Step.ask);
    await _sync.later();
    if (mounted && !_fromSettings) _go();
  }

  void _go() {
    if (_left) return;
    _left = true;
    SyncScreen.passed = true;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      pageBuilder: (_, _, _) => widget.next!,
      transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
      transitionDuration: const Duration(milliseconds: 350),
    ));
  }

  Widget _text(String s, {double size = 13, FontWeight? w, Color color = AppColors.sumiLight}) =>
      Text(s, textAlign: TextAlign.center, style: TextStyle(fontSize: size, fontWeight: w, color: color, height: 1.5));

  Widget _main(String label, VoidCallback onTap) => FilledButton(
        key: const ValueKey('sync-start'),
        onPressed: onTap,
        style: FilledButton.styleFrom(backgroundColor: AppColors.beni, foregroundColor: Colors.white, minimumSize: const Size.fromHeight(48), shape: const StadiumBorder()),
        child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)),
      );

  Widget _sub(String label) => OutlinedButton(
        key: const ValueKey('sync-later'),
        onPressed: _later,
        style: OutlinedButton.styleFrom(foregroundColor: AppColors.sumi, side: const BorderSide(color: AppColors.line), minimumSize: const Size.fromHeight(44), shape: const StadiumBorder()),
        child: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
      );

  List<Widget> _body() {
    final r = _sync.remaining;
    const gap = SizedBox(height: 10), wide = SizedBox(height: 24);
    return switch (_step) {
      _Step.checking => const [Center(child: CircularProgressIndicator(color: AppColors.beni))],
      _Step.offline => [
          _text(tr('그림 목록을 불러오지 못했어요. 인터넷 연결을 확인해 주세요.')),
          wide,
          _main(tr('다시 시도'), _check),
        ],
      _Step.done => [_text(tr('그림을 모두 받았어요.'))],
      _Step.ask => [
          _text(tr('장면 그림과 낱말 그림을 미리 받아 두면 빠르고 데이터 없이도 보입니다. 모바일 데이터라면 Wi-Fi 에서 받는 것을 권합니다.')),
          const SizedBox(height: 14),
          _text(trf('그림 {0}장 · 약 {1}MB', [r.pics, r.mb]), size: 15, w: FontWeight.w800, color: AppColors.sumi),
          wide,
          _main(trf('받기 (약 {0}MB)', [r.mb]), _start),
          if (!_fromSettings) ...[
            gap,
            _sub(tr('나중에 — 그림은 볼 때 받기')),
            gap,
            _text(tr('프로필의 설정에서 언제든 받을 수 있어요.'), size: 12, color: AppColors.muted),
          ],
        ],
      _Step.loading => [
          ValueListenableBuilder<SyncProgress>(
            valueListenable: _sync.progress,
            builder: (_, p, _) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(value: p.total == 0 ? null : p.ratio, minHeight: 10, backgroundColor: AppColors.washiDeep, color: AppColors.beni),
              ),
              gap,
              _text('${p.done} / ${p.total}', size: 12, color: AppColors.muted),
            ]),
          ),
          wide,
          _sub(_fromSettings ? tr('멈추기') : tr('나중에 — 멈추고 앱 먼저 열기')),
        ],
      _Step.failed => [
          _text(trf('그림 {0}장을 받지 못했어요. 인터넷 연결을 확인해 주세요.', [r.pics])),
          wide,
          _main(tr('다시 시도'), _start),
          if (!_fromSettings) ...[gap, _sub(tr('나중에 — 그림은 볼 때 받기'))],
        ],
    };
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.washi,
        appBar: _fromSettings ? AppBar(title: Text(tr('그림 내려받기'))) : null,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  if (!_fromSettings) ...[
                    Center(child: GradText(tr('터키어유니버스'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900))),
                    const SizedBox(height: 28),
                  ],
                  if (!_fromSettings || _step == _Step.loading) ...[
                    _text(_step == _Step.loading ? tr('그림을 내려받는 중') : tr('그림 내려받기'), size: 18, w: FontWeight.w800, color: AppColors.sumi),
                    const SizedBox(height: 14),
                  ],
                  ..._body(),
                ]),
              ),
            ),
          ),
        ),
      );
}
