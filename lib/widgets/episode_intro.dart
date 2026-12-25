import 'dart:convert';

import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/platform.dart';
import '../core/prefs.dart';
import '../core/theme.dart';
import '../data/db/app_database.dart';
import '../services/art_service.dart';
import '../services/dialogue_audio.dart';
import '../services/dialogue_service.dart';
import '../services/script_sync.dart';
import '../services/tts_service.dart';
import 'lemma_chips.dart';
import 'lemma_text.dart';

/// 회화 앞의 「새 단어」 — 그 편에 나오는 새 낱말(그 단계 구간의 낱말·회화에만 나오는 말)을 한 칸씩 보여 주고
/// 소리를 자동으로 들려준다(소리 끄기·건너뛰기). 베트남어앱 `episode_word_intro.dart` 를 터키어판으로(2026-12-03).
class EpisodeWordIntro extends StatefulWidget {
  final Dialogue dialogue;
  final VoidCallback onDone;
  const EpisodeWordIntro({super.key, required this.dialogue, required this.onDone});

  static const _soundKey = 'word_intro_sound';

  /// 이 편의 새 낱말(나오는 차례, 겹침 없이) — 단어장에 뜻이 있는 것만. 접미사는 넣지 않는다.
  static Future<List<WordRow>> wordsOf(Dialogue d) async {
    final bases = <String>[];
    for (final t in d.turns) {
      for (final l in t.lemmas) {
        if (l.base.isNotEmpty && !bases.contains(l.base)) bases.add(l.base);
      }
    }
    final found = await LemmaChips.lookup(bases);
    return [
      for (final b in bases)
        if (found[b] case final w? when (w.meaningKo ?? '').isNotEmpty && w.pos != 'suffix' && LemmaText.isNew(w.region, d.region)) w,
    ];
  }

  @override
  State<EpisodeWordIntro> createState() => _EpisodeWordIntroState();
}

class _EpisodeWordIntroState extends State<EpisodeWordIntro> {
  List<WordRow>? _words;
  final _page = PageController();
  int _i = 0;
  bool _sound = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await Prefs.getInstance();
    final words = await EpisodeWordIntro.wordsOf(widget.dialogue);
    if (!mounted) return;
    if (words.isEmpty) return widget.onDone();
    setState(() {
      _sound = p.getBool(EpisodeWordIntro._soundKey) ?? true;
      _words = words;
    });
    _say(0);
  }

  void _say(int i) {
    final w = _words;
    if (_sound && w != null && i < w.length) TtsService.instance.speak(w[i].word);
  }

  Future<void> _toggleSound() async {
    setState(() => _sound = !_sound);
    (await Prefs.getInstance()).setBool(EpisodeWordIntro._soundKey, _sound);
    _sound ? _say(_i) : TtsService.instance.stop();
  }

  void _next() {
    if (_i >= _words!.length - 1) return _finish();
    _page.nextPage(duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
  }

  void _finish() {
    TtsService.instance.stop();
    widget.onDone();
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = _words;
    if (words == null) return const Center(child: CircularProgressIndicator());
    final last = _i >= words.length - 1;
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 10, 0),
        child: Row(children: [
          Text(trf('새 단어 {0} / {1}', [_i + 1, words.length]), key: const ValueKey('word-intro-count'), style: const TextStyle(color: AppColors.sumi, fontSize: 14, fontWeight: FontWeight.w800)),
          const Spacer(),
          IconButton(
            key: const ValueKey('word-intro-sound'),
            tooltip: _sound ? tr('소리 끄기') : tr('소리 켜기'),
            onPressed: _toggleSound,
            icon: Icon(_sound ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: _sound ? AppColors.beni : AppColors.muted),
          ),
          TextButton(key: const ValueKey('word-intro-skip'), onPressed: _finish, child: Text(tr('건너뛰기'), style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w700))),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 2, 18, 0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(value: (_i + 1) / words.length, minHeight: 5, backgroundColor: AppColors.line, color: AppColors.ai),
        ),
      ),
      Expanded(
        child: PageView.builder(
          controller: _page,
          itemCount: words.length,
          onPageChanged: (i) {
            setState(() => _i = i);
            _say(i);
          },
          itemBuilder: (context, i) => _WordCard(words[i], onTap: () => TtsService.instance.speak(words[i].word)),
        ),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(18, 0, 18, 16 + bottomInset(context)),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: FilledButton(
            key: const ValueKey('word-intro-next'),
            onPressed: _next,
            style: FilledButton.styleFrom(backgroundColor: AppColors.sumi, foregroundColor: Colors.white),
            child: Text(last ? tr('문법 한 장 보기') : tr('다음'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          ),
        ),
      ),
    ]);
  }
}

class _WordCard extends StatelessWidget {
  final WordRow w;
  final VoidCallback onTap;
  const _WordCard(this.w, {required this.onTap});

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 420),
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
              decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(14)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                FutureBuilder<String?>(
                  future: ArtService.instance.urlFor(w.word, rank: w.rank),
                  builder: (_, s) => s.data == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(s.data!, height: 190, fit: BoxFit.contain, errorBuilder: (_, _, _) => const SizedBox.shrink()),
                          ),
                        ),
                ),
                Text(w.word, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.sumi, fontSize: 34, fontWeight: FontWeight.w800, height: 1.2)),
                const SizedBox(height: 12),
                Text(UiLang.trWord(w.meaningKo ?? '', w.word), textAlign: TextAlign.center, style: const TextStyle(color: AppColors.sumiLight, fontSize: 18, fontWeight: FontWeight.w700, height: 1.35)),
                const SizedBox(height: 14),
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const Icon(Icons.touch_app_rounded, size: 14, color: AppColors.muted),
                  const SizedBox(width: 4),
                  Text(tr('누르면 다시 들려줘요'), style: const TextStyle(color: AppColors.muted, fontSize: 11.5)),
                ]),
              ]),
            ),
          ),
        ),
      );
}

class GrammarPoint {
  final String id, title, ko;
  final RegExp? re;
  final Set<String> words, not;
  const GrammarPoint(this.id, this.title, this.ko, this.re, this.words, this.not);

  bool matches(String token) => !not.contains(token) && (words.contains(token) || (re?.hasMatch(token) ?? false));
}

/// 그 편에서 뽑은 문법 사항 하나 + 그 말이 처음 나온 대사.
class GrammarHit {
  final GrammarPoint point;
  final DialogueTurn turn;
  final String word;
  final int count;
  const GrammarHit(this.point, this.turn, this.word, this.count);
}

/// 회화 앞의 「문법 한 장」 — 이 편 대사에 나오는 문법 사항을 많이 나오는 것부터 [max]개, 짧게 보여 준다.
/// 같은 사항이 편마다 되풀이해 나오는 것이 뜻한 바다. 사항 표 = `assets/data/grammar/points_tr.json`(서버 원고).
class EpisodeGrammarIntro extends StatefulWidget {
  final Dialogue dialogue;
  final VoidCallback onDone;
  const EpisodeGrammarIntro({super.key, required this.dialogue, required this.onDone});

  static const max = 5;
  static List<GrammarPoint>? _points;
  static String note = '';

  static int _rev = 0; // 읽어 둔 원고의 번호

  static Future<List<GrammarPoint>> points() async {
    if (_points != null && _rev == ScriptSync.instance.rev) return _points!;
    _rev = ScriptSync.instance.rev;
    final j = json.decode(await ScriptSync.instance.load('grammar/points_tr.json')) as Map<String, dynamic>;
    note = '${j['note'] ?? ''}';
    Set<String> set(Object? v) => {for (final e in (v as List? ?? const [])) '$e'};
    return _points = [
      for (final p in (j['points'] as List).whereType<Map>())
        GrammarPoint('${p['id']}', '${p['title']}', '${p['ko']}', p['re'] == null ? null : RegExp('${p['re']}', unicode: true), set(p['words']), set(p['not'])),
    ];
  }

  static String _low(String s) => s.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();
  static final _tok = RegExp(r'[\p{L}]+', unicode: true);
  static final _var = RegExp(r'\{[a-z_]+\}');

  /// 이 편의 문법 사항 — 나온 횟수가 많은 것부터, 같으면 표의 차례대로.
  static List<GrammarHit> hitsOf(Dialogue d, List<GrammarPoint> points) {
    final hits = <GrammarHit>[];
    for (final p in points) {
      DialogueTurn? first;
      var word = '', n = 0;
      for (final t in d.turns) {
        for (final m in _tok.allMatches(_low(t.tl.replaceAll(_var, '')))) {
          final w = m.group(0)!;
          if (!p.matches(w)) continue;
          n++;
          if (first == null) {
            first = t;
            word = w;
          }
        }
      }
      if (first != null) hits.add(GrammarHit(p, first, word, n));
    }
    final order = {for (var i = 0; i < points.length; i++) points[i].id: i};
    hits.sort((a, b) => b.count != a.count ? b.count - a.count : order[a.point.id]! - order[b.point.id]!);
    return hits.take(max).toList();
  }

  @override
  State<EpisodeGrammarIntro> createState() => _EpisodeGrammarIntroState();
}

class _EpisodeGrammarIntroState extends State<EpisodeGrammarIntro> {
  List<GrammarHit>? _hits;

  @override
  void initState() {
    super.initState();
    () async {
      List<GrammarHit> hits = const [];
      try {
        hits = EpisodeGrammarIntro.hitsOf(widget.dialogue, await EpisodeGrammarIntro.points());
      } catch (_) {}
      if (!mounted) return;
      if (hits.isEmpty) return widget.onDone();
      setState(() => _hits = hits);
    }();
  }

  @override
  void dispose() {
    DialogueAudio.instance.stop();
    super.dispose();
  }

  /// 대사에서 그 낱말만 굵게.
  List<InlineSpan> _marked(String text, String word) {
    final i = EpisodeGrammarIntro._low(text).indexOf(word);
    if (i < 0 || i + word.length > text.length) return [TextSpan(text: text)];
    return [
      TextSpan(text: text.substring(0, i)),
      TextSpan(text: text.substring(i, i + word.length), style: const TextStyle(color: AppColors.beni, fontWeight: FontWeight.w900)),
      TextSpan(text: text.substring(i + word.length)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final hits = _hits;
    if (hits == null) return const Center(child: CircularProgressIndicator());
    final d = widget.dialogue;
    return Column(children: [
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(18, 14, 18, 8), children: [
          Text(tr('문법 한 장'), key: const ValueKey('grammar-intro'), style: const TextStyle(color: AppColors.sumi, fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.kinBright, borderRadius: BorderRadius.circular(10)),
            child: Text(tr(EpisodeGrammarIntro.note), style: const TextStyle(color: AppColors.sumi, fontSize: 13, fontWeight: FontWeight.w700, height: 1.45)),
          ),
          for (final h in hits)
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(12)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(h.point.title, style: const TextStyle(color: AppColors.ai, fontSize: 15, fontWeight: FontWeight.w800))),
                  Text(h.count == 1 && UiLang.code != 'ko' ? tr('이 편에 한 번') : trf('이 편에 {0}번', [h.count]), /* 「1 times」 방지 */ style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                ]),
                const SizedBox(height: 6),
                Text(h.point.ko, style: const TextStyle(color: AppColors.sumiLight, fontSize: 13, height: 1.5)),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () => speakTurn(d, h.turn),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Padding(padding: EdgeInsets.only(top: 2, right: 6), child: Icon(Icons.volume_up, size: 16, color: AppColors.beni)),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text.rich(TextSpan(style: const TextStyle(color: AppColors.sumi, fontSize: 16, fontWeight: FontWeight.w700, height: 1.4), children: _marked(h.turn.tl.replaceAll(EpisodeGrammarIntro._var, '…'), h.word))),
                        Text(h.turn.ko.replaceAll(EpisodeGrammarIntro._var, '…'), style: const TextStyle(color: AppColors.muted, fontSize: 12.5, height: 1.4)),
                      ]),
                    ),
                  ]),
                ),
              ]),
            ),
        ]),
      ),
      Padding(
        padding: EdgeInsets.fromLTRB(18, 0, 18, 16 + bottomInset(context)),
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: FilledButton(
            key: const ValueKey('grammar-intro-next'),
            onPressed: widget.onDone,
            style: FilledButton.styleFrom(backgroundColor: AppColors.sumi, foregroundColor: Colors.white),
            child: Text(tr('회화 보기'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          ),
        ),
      ),
    ]);
  }
}
