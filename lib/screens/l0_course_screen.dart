import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../services/ko_reading.dart';
import '../services/script_sync.dart';
import '../services/tts_service.dart';
import '../services/usage.dart';

/// L0 자주 쓰는 문장 — 하루 20문장, 2일차부터 맨 위에 누적 복습(필수). 베트남어앱 「L0 자주 쓰는 문장」 과정을 본보기로(2026-12-02).
/// 누적 복습 = 플래시카드: 한국어 뜻을 보고 말해 본 뒤 뒤집고, 아는 문장만 체크한다. 「달성률 보기」로 언제든 끝낸다.
/// 달성률 = 복습 묶음 가운데 아는 문장의 비율. 낮아도 그대로 보여 주고 칭찬만 한다.
/// 자료 `assets/data/sentences/tr_l0_sentences.json`(서버 원고가 있으면 그것), 무료.
class L0Item {
  final String id, tl, rd, ko;
  const L0Item(this.id, this.tl, this.rd, this.ko);
}

class L0Data {
  static const perDay = 20;
  static const _rel = 'sentences/tr_l0_sentences.json';
  static const _kDone = 'l0_days_done';
  static const _kRate = 'l0_rate_';
  static Future<List<L0Item>>? _f;

  static Future<List<L0Item>> load() => _f ??= ScriptSync.instance.load(_rel).then(parse);

  static List<L0Item> parse(String raw) => [
        for (final s in (jsonDecode(raw) as Map<String, dynamic>)['sets'] as List)
          for (final x in (s as Map<String, dynamic>)['sentences'] as List)
            L0Item(x['id'] as String, x['tl'] as String, x['rd'] as String? ?? '', x['ko'] as String? ?? ''),
      ];

  static int dayCount(int n) => (n / perDay).ceil();

  /// [day] 는 1부터. 그날의 새 문장.
  static List<L0Item> ofDay(List<L0Item> all, int day) => all.skip((day - 1) * perDay).take(perDay).toList();

  /// [day] 앞날까지의 문장 전부(누적 복습 묶음).
  static List<L0Item> before(List<L0Item> all, int day) => all.take((day - 1) * perDay).toList();

  static Future<Set<int>> doneDays() async =>
      {for (final s in (await Prefs.getInstance()).getStringList(_kDone) ?? const <String>[]) int.tryParse(s) ?? 0}..remove(0);

  static Future<void> markDone(int day) async {
    final p = await Prefs.getInstance();
    final s = {...(p.getStringList(_kDone) ?? const <String>[]), '$day'};
    await p.setStringList(_kDone, s.toList());
  }

  /// 그날 누적 복습의 마지막 달성률(%) — 아직 안 했으면 null.
  static Future<int?> rate(int day) async => int.tryParse((await Prefs.getInstance()).getString('$_kRate$day') ?? '');

  static Future<void> setRate(int day, int pct) async => (await Prefs.getInstance()).setString('$_kRate$day', '$pct');

  static String praise(int pct) => pct >= 80
      ? tr('대단해요! 이 문장들은 이제 내 것이에요.')
      : pct >= 50
          ? tr('절반을 넘었어요. 잘하고 있어요!')
          : tr('괜찮아요. 누적 복습을 며칠만 이어 가면 금방 올라가요.');
}

/// 날짜 목록.
class L0CourseScreen extends StatefulWidget {
  const L0CourseScreen({super.key});
  @override
  State<L0CourseScreen> createState() => _L0CourseScreenState();
}

class _L0CourseScreenState extends State<L0CourseScreen> {
  List<L0Item>? _all;
  Set<int> _done = {};
  final Map<int, int> _rates = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await L0Data.load();
    final done = await L0Data.doneDays();
    final rates = <int, int>{};
    for (var d = 2; d <= L0Data.dayCount(all.length); d++) {
      final r = await L0Data.rate(d);
      if (r != null) rates[d] = r;
    }
    if (!mounted) return;
    setState(() {
      _all = all;
      _done = done;
      _rates
        ..clear()
        ..addAll(rates);
    });
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(tr('L0 자주 쓰는 문장'))),
      body: all == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)),
              children: [
                Text(tr('튀르키예 사람들이 정말 많이 쓰는 문장입니다. 하루 20문장씩 익히고, 둘째 날부터는 앞에서 배운 문장을 먼저 복습해요.'),
                    style: const TextStyle(fontSize: 13, color: AppColors.sumiLight, height: 1.5)),
                const SizedBox(height: 4),
                Text(trf('{0}/{1}일 마침 · 문장 {2}개', [_done.length, L0Data.dayCount(all.length), all.length]),
                    style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                const SizedBox(height: 12),
                for (var d = 1; d <= L0Data.dayCount(all.length); d++) _dayTile(all, d),
              ],
            ),
    );
  }

  Widget _dayTile(List<L0Item> all, int d) {
    final items = L0Data.ofDay(all, d);
    final next = !_done.contains(d) && (d == 1 || _done.contains(d - 1));
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: next ? AppColors.washiDeep : AppColors.washi,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: next ? AppColors.ai : AppColors.line, width: next ? 1.4 : 1),
        ),
        child: InkWell(
          key: ValueKey('l0-day-$d'),
          borderRadius: BorderRadius.circular(12),
          onTap: () async {
            await openFull(context, (_) => L0DayScreen(day: d));
            _load();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(children: [
              SizedBox(
                width: 56,
                child: Text(trf('{0}일차', [d]), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.ai)),
              ),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(items.first.tl, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.sumi)),
                  Text(
                    '${trf('문장 {0}개', [items.length])}${d > 1 ? ' · ${trf('누적 복습 {0}개', [(d - 1) * L0Data.perDay])}' : ''}${_rates[d] != null ? ' · ${trf('달성률 {0}%', [_rates[d]!])}' : ''}',
                    style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                  ),
                ]),
              ),
              if (_done.contains(d))
                const Icon(Icons.check_circle, color: AppColors.matcha, size: 20)
              else if (next)
                Text(tr('다음'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.ai)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// 하루치 — 맨 위 누적 복습(2일차부터) + 오늘 문장 20개.
class L0DayScreen extends StatefulWidget {
  final int day;
  const L0DayScreen({super.key, required this.day});
  @override
  State<L0DayScreen> createState() => _L0DayScreenState();
}

class _L0DayScreenState extends State<L0DayScreen> {
  List<L0Item>? _all;
  int? _rate;

  @override
  void initState() {
    super.initState();
    Usage.l0(widget.day);
    L0Data.load().then((all) async {
      final r = await L0Data.rate(widget.day);
      if (mounted) {
        setState(() {
          _all = all;
          _rate = r;
        });
      }
    });
  }

  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  Future<void> _review() async {
    final pct = await openFull<int>(context, (_) => L0ReviewScreen(items: L0Data.before(_all!, widget.day)));
    if (pct == null) return;
    await L0Data.setRate(widget.day, pct);
    if (mounted) setState(() => _rate = pct);
  }

  Future<void> _finish() async {
    await L0Data.markDone(widget.day);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    if (all == null) {
      return const Scaffold(backgroundColor: AppColors.washi, body: Center(child: CircularProgressIndicator()));
    }
    final items = L0Data.ofDay(all, widget.day);
    final needReview = widget.day > 1;
    final canFinish = !needReview || _rate != null;
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(trf('{0}일차', [widget.day])), actions: const [KoReadingToggleAction()]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        children: [
          if (needReview) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: AppColors.washiDeep, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.ai, width: 1.2)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tr('누적 복습 (먼저 해요)'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                const SizedBox(height: 4),
                Text(
                  _rate == null
                      ? trf('앞에서 배운 {0}문장을 카드로 다시 봐요. 달성률이 낮게 나와도 괜찮아요.', [(widget.day - 1) * L0Data.perDay])
                      : '${trf('달성률 {0}%', [_rate!])} · ${L0Data.praise(_rate!)}',
                  style: const TextStyle(fontSize: 12.5, color: AppColors.sumiLight, height: 1.45),
                ),
                const SizedBox(height: 10),
                FilledButton(
                  key: const ValueKey('l0-review'),
                  style: FilledButton.styleFrom(backgroundColor: AppColors.ai, minimumSize: const Size.fromHeight(44)),
                  onPressed: _review,
                  child: Text(_rate == null ? tr('누적 복습 시작') : tr('한 번 더 복습')),
                ),
              ]),
            ),
            const SizedBox(height: 16),
          ],
          Text(tr('오늘 문장'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.sumi)),
          const SizedBox(height: 8),
          for (final (i, x) in items.indexed) _SentenceRow(n: i + 1, item: x),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottomInset(context)),
        child: FilledButton(
          key: const ValueKey('l0-finish'),
          style: FilledButton.styleFrom(backgroundColor: AppColors.ai, minimumSize: const Size.fromHeight(50)),
          onPressed: canFinish ? _finish : null,
          child: Text(canFinish ? tr('오늘 문장 마침') : tr('누적 복습을 먼저 해요')),
        ),
      ),
    );
  }
}

class _SentenceRow extends StatelessWidget {
  final int n;
  final L0Item item;
  const _SentenceRow({required this.n, required this.item});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Material(
          color: AppColors.washi,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: AppColors.line)),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => TtsService.instance.speak(item.tl),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 10),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 26, child: Text('$n', style: const TextStyle(fontSize: 12, color: AppColors.muted, fontWeight: FontWeight.w700))),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.tl, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.sumi, height: 1.3)),
                    KoReadingText(item.rd, style: const TextStyle(fontSize: 12, color: AppColors.ai)),
                    const SizedBox(height: 2),
                    Text(item.ko, style: const TextStyle(fontSize: 13, color: AppColors.sumiLight)),
                  ]),
                ),
                const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.volume_up_outlined, size: 20, color: AppColors.muted)),
              ]),
            ),
          ),
        ),
      );
}

/// 누적 복습 — 플래시카드. 끝내면 달성률(%)을 돌려준다.
class L0ReviewScreen extends StatefulWidget {
  final List<L0Item> items;
  const L0ReviewScreen({super.key, required this.items});
  @override
  State<L0ReviewScreen> createState() => _L0ReviewScreenState();
}

class _L0ReviewScreenState extends State<L0ReviewScreen> {
  late final List<L0Item> _q = [...widget.items]..shuffle();
  int _i = 0;
  bool _flipped = false, _result = false;
  final Set<String> _known = {};

  int get _pct => _q.isEmpty ? 0 : (_known.length * 100 / _q.length).round();

  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  void _flip() {
    setState(() => _flipped = true);
    TtsService.instance.speak(_q[_i].tl);
  }

  void _next(bool known) {
    if (known) _known.add(_q[_i].id);
    if (_i + 1 >= _q.length) {
      setState(() => _result = true);
    } else {
      setState(() {
        _i++;
        _flipped = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_result) return _resultView(context);
    final x = _q[_i];
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(
        title: Text('${tr('누적 복습')} ${_i + 1}/${_q.length}'),
        actions: [
          const KoReadingToggleAction(),
          TextButton(key: const ValueKey('l0-show-rate'), onPressed: () => setState(() => _result = true), child: Text(tr('달성률 보기'))),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)),
        child: Column(children: [
          LinearProgressIndicator(value: (_i + 1) / _q.length, color: AppColors.ai, backgroundColor: AppColors.line),
          const SizedBox(height: 16),
          Expanded(
            child: Material(
              color: AppColors.washiDeep,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.line)),
              child: InkWell(
                key: const ValueKey('l0-card'),
                borderRadius: BorderRadius.circular(16),
                onTap: _flipped ? () => TtsService.instance.speak(x.tl) : _flip,
                child: Center(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(x.ko, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.sumi, height: 1.4)),
                      const SizedBox(height: 18),
                      if (_flipped) ...[
                        Text(x.tl, textAlign: TextAlign.center, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.ai, height: 1.3)),
                        const SizedBox(height: 6),
                        KoReadingText(x.rd, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: AppColors.sumiLight)),
                      ] else
                        Text(tr('터키어로 말해 본 뒤 카드를 눌러요'), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                    ]),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (_flipped)
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  key: const ValueKey('l0-not-yet'),
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50), foregroundColor: AppColors.sumi, side: const BorderSide(color: AppColors.line)),
                  onPressed: () => _next(false),
                  child: Text(tr('아직이에요')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  key: const ValueKey('l0-known'),
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50), backgroundColor: AppColors.ai),
                  onPressed: () => _next(true),
                  child: Text(tr('알아요')),
                ),
              ),
            ])
          else
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50), backgroundColor: AppColors.ai),
              onPressed: _flip,
              child: Text(tr('카드 뒤집기')),
            ),
        ]),
      ),
    );
  }

  Widget _resultView(BuildContext context) => Scaffold(
        backgroundColor: AppColors.washi,
        appBar: AppBar(title: Text(tr('누적 복습'))),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(trf('달성률 {0}%', [_pct]), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: AppColors.ai)),
              const SizedBox(height: 6),
              Text(trf('{0}문장 가운데 {1}문장을 알아요', [_q.length, _known.length]), style: const TextStyle(fontSize: 14, color: AppColors.sumiLight)),
              const SizedBox(height: 14),
              Text(L0Data.praise(_pct), textAlign: TextAlign.center, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.sumi, height: 1.5)),
              const SizedBox(height: 22),
              FilledButton(
                key: const ValueKey('l0-review-done'),
                style: FilledButton.styleFrom(minimumSize: const Size(220, 50), backgroundColor: AppColors.ai),
                onPressed: () => Navigator.of(context).pop(_pct),
                child: Text(tr('오늘 문장으로')),
              ),
            ]),
          ),
        ),
      );
}
