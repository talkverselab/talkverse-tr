import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/pane.dart';
import '../core/platform.dart';
import '../core/prefs.dart';
import '../core/script_reload.dart';
import '../core/theme.dart';
import '../services/dialogue_audio.dart';
import '../services/ko_reading.dart';
import '../services/script_sync.dart';
import '../services/usage.dart';
import '../widgets/l0_map.dart';

/// L0 자주 쓰는 문장 — 베트남어앱 「L0 자주 쓰는 문장」 과정을 본보기로(2026-12-02).
/// 12-13(uk L0_MAP_GUIDE, 본보기 = 한국어앱 L0 상황 지도): 하루 20문장 대신 12문장 안팎 **상황 묶음**(첫 인사·가게에서 사기…)으로 나누고
/// 묶음을 **동네 지도의 장소 핀**에 건다. 핀 = 「끝낸 묶음/묶음 수」. 전부 무료.
/// 둘째 묶음부터 맨 위에 누적 복습(필수, 앞 묶음 문장 전부) = 플래시카드: 한국어 뜻을 보고 말해 본 뒤 뒤집고, 아는 문장만 체크한다.
/// 달성률 = 복습 묶음 가운데 아는 문장의 비율. 낮아도 그대로 보여 주고 칭찬만 한다.
/// 자료 `assets/data/sentences/tr_l0_sentences.json`(문장) + `tr_l0_bundles.json`(묶음 표) + `assets/data/map_places.json`(장소) — 서버 원고가 있으면 그것.
class L0Item {
  final String id, tl, rd, ko;
  const L0Item(this.id, this.tl, this.rd, this.ko);
}

/// 상황 묶음 — 문장 번호 목록 + 동네 지도 장소.
class L0Bundle {
  final String id, title, place;
  final List<String> ids;
  const L0Bundle(this.id, this.title, this.place, this.ids);
}

class L0Data {
  /// 묶음 표가 없을 때 이만큼씩 나눈다.
  static const perBundle = 12;

  /// 옛 「하루 20문장」 크기(옛 진도를 옮길 때만 쓴다).
  static const oldPerDay = 20;
  static const _rel = 'sentences/tr_l0_sentences.json';
  static const bundleRel = 'sentences/tr_l0_bundles.json';
  static const _kOldDays = 'l0_days_done';
  static const _kDone = 'l0_bundles_done';
  static const _kRate = 'l0_bundle_rate_';
  static const _kMigrated = 'l0_bundles_mig_v1';

  /// 지금 쓰는 묶음 차례(load·arrange 가 채운다). n번째 묶음 = bundles[n-1].
  static List<L0Bundle> bundles = const [];
  static List<int> _sizes = const [];
  static Future<List<L0Item>>? _f;

  /// 읽어 둔 것 비우기(시험이 화면마다 새로 읽게) — 지도도 함께.
  static void clear() {
    _f = null;
    L0Place.clear();
  }

  /// 문장을 묶음 차례로 늘어놓아 돌려준다. 묶음 표를 못 읽으면 파일 차례대로 [perBundle] 개씩.
  static int _rev = 0; // 읽어 둔 원고의 번호 — 서버 원고가 새로 들어오면 다시 읽는다
  static Future<List<L0Item>> load() {
    if (_rev != ScriptSync.instance.rev) clear();
    _rev = ScriptSync.instance.rev;
    return _f ??= _read();
  }

  static Future<List<L0Item>> _read() async {
        final all = parse(await ScriptSync.instance.load(_rel));
        var table = const <L0Bundle>[];
        try {
          table = parseBundles(await ScriptSync.instance.load(bundleRel));
        } catch (_) {}
        final out = arrange(all, table);
        if (table.isNotEmpty) {
          try {
            await migrate(all, bundles);
          } catch (_) {}
        }
        return out;
      }

  static List<L0Item> parse(String raw) => [
        for (final s in (jsonDecode(raw) as Map<String, dynamic>)['sets'] as List)
          for (final x in (s as Map<String, dynamic>)['sentences'] as List)
            L0Item(x['id'] as String, x['tl'] as String, x['rd'] as String? ?? '', x['ko'] as String? ?? ''),
      ];

  static List<L0Bundle> parseBundles(String raw) => [
        for (final s in ((jsonDecode(raw) as Map<String, dynamic>)['sets'] as List).cast<Map<String, dynamic>>())
          L0Bundle(s['id'] as String, s['title'] as String? ?? '', s['place'] as String? ?? '', (s['ids'] as List).cast<String>()),
      ];

  /// 문장을 묶음 차례로 다시 늘어놓고 [bundles] 를 정한다. 없는 문장 번호는 건너뛰고(서버 원고와 어긋나도 괜찮게),
  /// 표에 없는 문장은 맨 뒤 묶음에 붙인다. 표가 없으면 파일 차례대로 [perBundle] 개씩 「n묶음」.
  static List<L0Item> arrange(List<L0Item> all, List<L0Bundle> table) {
    final by = {for (final x in all) x.id: x};
    final out = <L0Item>[], sizes = <int>[], kept = <L0Bundle>[];
    for (final t in table) {
      final part = [for (final id in t.ids) ?by.remove(id)];
      if (part.isEmpty) continue;
      out.addAll(part);
      sizes.add(part.length);
      kept.add(L0Bundle(t.id, t.title, t.place, [for (final x in part) x.id]));
    }
    if (kept.isEmpty) {
      final n = (all.length / perBundle).ceil();
      bundles = [
        for (var d = 1; d <= n; d++) L0Bundle('part$d', '', '', [for (final x in all.skip((d - 1) * perBundle).take(perBundle)) x.id]),
      ];
      _sizes = [for (final b in bundles) b.ids.length];
      return all;
    }
    if (by.isNotEmpty) {
      final last = kept.removeLast();
      kept.add(L0Bundle(last.id, last.title, last.place, [...last.ids, ...by.keys]));
      out.addAll(by.values);
      sizes[sizes.length - 1] += by.length;
    }
    bundles = kept;
    _sizes = sizes;
    return out;
  }

  static int get count => bundles.length;
  static L0Bundle? bundleOf(int n) => n >= 1 && n <= bundles.length ? bundles[n - 1] : null;
  static int _start(int n) => _sizes.take(n - 1).fold<int>(0, (a, b) => a + b);

  /// 묶음 이름(상황, 화면 언어로). 표가 없으면 「n묶음」.
  static String titleOf(int n) {
    final t = bundleOf(n)?.title ?? '';
    return t.isEmpty ? trf('{0}묶음', [n]) : tr(t);
  }

  /// [n] 번째 묶음(1부터)의 새 문장 — [all] 은 [load] 가 돌려준 묶음 차례.
  static List<L0Item> newOf(List<L0Item> all, int n) => n < 1 || n > _sizes.length ? const [] : all.skip(_start(n)).take(_sizes[n - 1]).toList();

  /// [n] 번째 묶음 앞 묶음들의 문장 전부(누적 복습).
  static List<L0Item> reviewOf(List<L0Item> all, int n) => all.take(_start(n.clamp(1, _sizes.length + 1))).toList();

  static Future<Set<String>> doneBundles() async => ((await Prefs.getInstance()).getStringList(_kDone) ?? const <String>[]).toSet();

  static Future<void> markDone(String bundle) async {
    final p = await Prefs.getInstance();
    await p.setStringList(_kDone, {...(p.getStringList(_kDone) ?? const <String>[]), bundle}.toList());
  }

  /// 그 묶음 누적 복습의 마지막 달성률(%) — 아직 안 했으면 null.
  static Future<int?> rate(String bundle) async => int.tryParse((await Prefs.getInstance()).getString('$_kRate$bundle') ?? '');

  static Future<void> setRate(String bundle, int pct) async => (await Prefs.getInstance()).setString('$_kRate$bundle', '$pct');

  /// 옛 「하루 20문장」 마친 날(`l0_days_done`) → 끝낸 묶음(한 번만, 몇 번 불러도 같다). 옛 기록은 지우지 않는다.
  /// 묶음의 문장이 모두 옛날에 마친 날 안에 있으면 끝낸 묶음. [fileOrder] = 문장 파일 차례(옛 N일차 = 20개씩 N번째).
  static Future<void> migrate(List<L0Item> fileOrder, List<L0Bundle> table) async {
    final p = await Prefs.getInstance();
    if (p.getBool(_kMigrated) ?? false) return;
    final oldDays = (p.getStringList(_kOldDays) ?? const <String>[]).map(int.tryParse).whereType<int>().toSet();
    if (oldDays.isNotEmpty) {
      final idx = {for (final (i, x) in fileOrder.indexed) x.id: i};
      bool inDone(String id) => idx[id] != null && oldDays.contains(idx[id]! ~/ oldPerDay + 1);
      final done = {...(p.getStringList(_kDone) ?? const <String>[])};
      for (final b in table) {
        if (b.ids.isNotEmpty && b.ids.every(inDone)) done.add(b.id);
      }
      await p.setStringList(_kDone, done.toList());
    }
    await p.setBool(_kMigrated, true);
  }

  static String praise(int pct) => pct >= 80
      ? tr('대단해요! 이 문장들은 이제 내 것이에요.')
      : pct >= 50
          ? tr('절반을 넘었어요. 잘하고 있어요!')
          : tr('괜찮아요. 누적 복습을 며칠만 이어 가면 금방 올라가요.');
}

/// 첫 화면 — 안내, 동네 지도(장소 핀 = 상황 묶음), 묶음 목록(위에서부터 차례로).
class L0CourseScreen extends StatefulWidget {
  const L0CourseScreen({super.key});
  @override
  State<L0CourseScreen> createState() => _L0CourseScreenState();
}

class _L0CourseScreenState extends State<L0CourseScreen> with ScriptReload {
  @override
  void onScript() => _load();

  List<L0Item>? _all;
  List<L0Place> _places = const [];
  Set<String> _done = {};
  final Map<String, int> _rates = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await L0Data.load();
    final places = await L0Place.load();
    final done = await L0Data.doneBundles();
    final rates = <String, int>{};
    for (final b in L0Data.bundles.skip(1)) {
      final r = await L0Data.rate(b.id);
      if (r != null) rates[b.id] = r;
    }
    if (!mounted) return;
    setState(() {
      _all = all;
      _places = places;
      _done = done;
      _rates
        ..clear()
        ..addAll(rates);
    });
  }

  bool _isDone(int n) => _done.contains(L0Data.bundleOf(n)?.id);

  /// 다음에 할 묶음 = 아직 안 끝낸 첫 묶음.
  int get _next {
    for (var n = 1; n <= L0Data.count; n++) {
      if (!_isDone(n)) return n;
    }
    return 0;
  }

  L0Place? _placeOf(int n) {
    final id = L0Data.bundleOf(n)?.place;
    for (final p in _places) {
      if (p.id == id) return p;
    }
    return null;
  }

  Future<void> _open(int n, {VoidCallback? before}) async {
    before?.call();
    await openFull(context, (_) => L0BundleScreen(n: n));
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    final doneCount = [for (var n = 1; n <= L0Data.count; n++) n].where(_isDone).length;
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(tr('L0 자주 쓰는 문장'))),
      body: all == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)),
              children: [
                Text(tr('튀르키예 사람들이 정말 많이 쓰는 문장입니다. 상황마다 12문장 안팎으로 묶었어요. 둘째 묶음부터는 앞에서 배운 문장을 먼저 복습해요.'),
                    style: const TextStyle(fontSize: 13, color: AppColors.sumiLight, height: 1.5)),
                const SizedBox(height: 4),
                Text(trf('{0}/{1}묶음 마침 · 문장 {2}개', [doneCount, L0Data.count, all.length]), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                if (_places.isNotEmpty && L0Data.bundles.any((b) => b.place.isNotEmpty)) ...[
                  const SizedBox(height: 12),
                  _map(all),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
                    child: Text(tr('장소를 누르면 그곳의 상황이 펼쳐져요'), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  ),
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                  child: Text(tr('상황 목록 · 위에서부터 차례로'), style: const TextStyle(color: AppColors.muted, fontSize: 12.5, fontWeight: FontWeight.w700)),
                ),
                for (var n = 1; n <= L0Data.count; n++) _bundleTile(all, n),
              ],
            ),
    );
  }

  /// 동네 지도 — 장소 핀 = 그곳의 상황 묶음들. 핀 위 숫자 = 끝낸 묶음 / 묶음 수.
  Widget _map(List<L0Item> all) {
    final at = <String, List<int>>{};
    for (var n = 1; n <= L0Data.count; n++) {
      (at[L0Data.bundles[n - 1].place] ??= []).add(n);
    }
    final places = [for (final p in _places) if (at.containsKey(p.id)) p];
    return L0PlaceMap(
      key: const ValueKey('l0-map'),
      places: places,
      total: {for (final p in places) p.id: at[p.id]!.length},
      done: {for (final p in places) p.id: at[p.id]!.where(_isDone).length},
      onTap: (p) => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        backgroundColor: AppColors.washi,
        builder: (sheet) => SafeArea(
          child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(children: [
                Text(p.emoji, style: const TextStyle(fontSize: 26)),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(trf('{0} · 상황 {1}개', [tr(p.name), at[p.id]!.length]),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.sumi)),
                ),
              ]),
            ),
            for (final n in at[p.id]!) _bundleTile(all, n, before: () => Navigator.pop(sheet)),
          ]),
        ),
      ),
    );
  }

  Widget _bundleTile(List<L0Item> all, int n, {VoidCallback? before}) {
    final items = L0Data.newOf(all, n);
    final b = L0Data.bundleOf(n)!;
    final done = _isDone(n);
    final next = n == _next;
    final place = _placeOf(n);
    final rate = _rates[b.id];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: next ? AppColors.washiDeep : AppColors.washi,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: next ? AppColors.ai : AppColors.line, width: next ? 1.4 : 1),
        ),
        child: InkWell(
          key: ValueKey('l0-bundle-$n${before == null ? '' : '-sheet'}'),
          borderRadius: BorderRadius.circular(12),
          onTap: () => _open(n, before: before),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(children: [
              SizedBox(
                width: 34,
                child: Text(place?.emoji ?? '$n', textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.ai)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('$n. ${L0Data.titleOf(n)}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.sumi)),
                  if (items.isNotEmpty)
                    Text(items.first.tl, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: AppColors.sumiLight)),
                  Text(
                    [
                      if (place != null) tr(place.name),
                      trf('문장 {0}개', [items.length]),
                      if (n > 1) trf('누적 복습 {0}개', [L0Data.reviewOf(all, n).length]),
                      if (rate != null) trf('달성률 {0}%', [rate]),
                    ].join(' · '),
                    style: const TextStyle(fontSize: 11.5, color: AppColors.muted),
                  ),
                ]),
              ),
              if (done)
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

/// 묶음 하나 — 맨 위 누적 복습(둘째 묶음부터) + 이 상황 문장.
class L0BundleScreen extends StatefulWidget {
  /// 묶음 차례(1부터).
  final int n;
  const L0BundleScreen({super.key, required this.n});
  @override
  State<L0BundleScreen> createState() => _L0BundleScreenState();
}

class _L0BundleScreenState extends State<L0BundleScreen> {
  List<L0Item>? _all;
  int? _rate;

  String get _id => L0Data.bundleOf(widget.n)?.id ?? 'part${widget.n}';

  @override
  void initState() {
    super.initState();
    Usage.l0(widget.n);
    L0Data.load().then((all) async {
      final r = await L0Data.rate(_id);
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
    DialogueAudio.instance.stop();
    super.dispose();
  }

  Future<void> _review() async {
    final pct = await openFull<int>(context, (_) => L0ReviewScreen(items: L0Data.reviewOf(_all!, widget.n)));
    if (pct == null) return;
    await L0Data.setRate(_id, pct);
    if (mounted) setState(() => _rate = pct);
  }

  Future<void> _finish() async {
    await L0Data.markDone(_id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    if (all == null) {
      return const Scaffold(backgroundColor: AppColors.washi, body: Center(child: CircularProgressIndicator()));
    }
    final items = L0Data.newOf(all, widget.n);
    final reviewCount = L0Data.reviewOf(all, widget.n).length;
    final needReview = widget.n > 1 && reviewCount > 0;
    final canFinish = !needReview || _rate != null;
    return Scaffold(
      backgroundColor: AppColors.washi,
      appBar: AppBar(title: Text(L0Data.titleOf(widget.n)), actions: const [KoReadingToggleAction()]),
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
                  _rate == null ? trf('앞에서 배운 {0}문장을 카드로 다시 봐요. 달성률이 낮게 나와도 괜찮아요.', [reviewCount]) : '${trf('달성률 {0}%', [_rate!])} · ${L0Data.praise(_rate!)}',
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
          Text(tr('이 상황 문장'), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.sumi)),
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
          child: Text(canFinish ? tr('이 상황 마침') : tr('누적 복습을 먼저 해요')),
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
            onTap: () => speakL0(item.id, item.tl),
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
    DialogueAudio.instance.stop();
    super.dispose();
  }

  void _flip() {
    setState(() => _flipped = true);
    speakL0(_q[_i].id, _q[_i].tl);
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
                onTap: _flipped ? () => speakL0(x.id, x.tl) : _flip,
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
                        Text(tr('튀르키예어로 말해 본 뒤 카드를 눌러요'), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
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
                child: Text(tr('문장으로 돌아가기')),
              ),
            ]),
          ),
        ),
      );
}
