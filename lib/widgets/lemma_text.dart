import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/prefs.dart';
import '../core/theme.dart';
import '../data/db/app_database.dart';
import '../services/dialogue_service.dart';
import 'lemma_chips.dart';

/// 회화 문장을 내용어(레마) 단위로 나눈다 — 단어장에 있는 말은 밑줄, 누르면 단어창(일본어앱 2026-11-07 §6).
/// 없는 말·기능어는 그냥 글자. 문장 줄을 누르는 동작(턴 이동)은 낱말 밖을 누르면 그대로 된다.
class LemmaText extends StatefulWidget {
  final String text;
  final List<Lemma> lemmas;
  final TextStyle style;
  /// 이 문장이 든 편의 단계(R0~R4). 주면 그 단계에서 새로 나오는 낱말에만 밑줄을 긋고,
  /// 앞 단계에서 배운 것으로 치는 낱말은 「누적 단어 포함」을 켰을 때만 긋는다. 안 주면 단어장에 있는 말 전부.
  final String? level;
  const LemmaText({super.key, required this.text, required this.lemmas, required this.style, this.level});

  /// 이 낱말이 그 단계에서 새 낱말인가 — 절벽 구간 R1~R5(= L0~L4)가 편의 단계보다 앞이면 누적 단어.
  static bool isNew(String? wordRegion, String? level) {
    final lv = RegExp(r'^R([0-4])$').firstMatch(level ?? '');
    final wr = RegExp(r'^R([1-5])$').firstMatch(wordRegion ?? '');
    if (lv == null || wr == null) return true; // 회화에만 나오는 말(conv)·단계 모름
    final n = int.parse(lv.group(1)!);
    return int.parse(wr.group(1)!) - 1 >= (n < 1 ? 1 : n); // R0·R1 편 = L1
  }

  /// [surface] 가 낱말 첫머리로 나오는 자리([at] 부터). 다른 낱말 속 글자(kal 의 al)에는 걸리지 않게 한다. 없으면 -1.
  static int wordAt(String text, String surface, int at) {
    if (surface.isEmpty) return -1;
    final letter = RegExp(r'\p{L}', unicode: true);
    for (var i = text.indexOf(surface, at); i >= 0; i = text.indexOf(surface, i + 1)) {
      final e = i + surface.length;
      if ((i == 0 || !letter.hasMatch(text[i - 1])) && (e == text.length || !letter.hasMatch(text[e]))) return i;
    }
    return -1;
  }

  @override
  State<LemmaText> createState() => _LemmaTextState();
}

class _LemmaTextState extends State<LemmaText> {
  Map<String, WordRow> _found = const {};
  final List<TapGestureRecognizer> _taps = [];

  @override
  void initState() {
    super.initState();
    CumWords.load();
    CumWords.show.addListener(_onCum);
    _load();
  }

  void _onCum() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(LemmaText old) {
    super.didUpdateWidget(old);
    if (old.text != widget.text) _load();
  }

  Future<void> _load() async {
    final text = widget.text;
    final found = await LemmaChips.lookup({for (final l in widget.lemmas) l.base}.toList());
    if (mounted && text == widget.text) setState(() => _found = found);
  }

  void _clearTaps() {
    for (final t in _taps) {
      t.dispose();
    }
    _taps.clear();
  }

  @override
  void dispose() {
    CumWords.show.removeListener(_onCum);
    _clearTaps();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _clearTaps();
    final text = widget.text;
    final spans = <InlineSpan>[];
    var at = 0;
    for (final l in widget.lemmas) {
      final w = _found[l.base];
      final i = LemmaText.wordAt(text, l.surface, at);
      if (i < 0) continue;
      if (w == null) continue; // 단어장에 없는 말은 앞뒤 글자와 함께 그대로 둔다
      if (!CumWords.show.value && !LemmaText.isNew(w.region, widget.level)) continue; // 앞 단계 낱말은 「누적 단어 포함」일 때만
      if (i > at) spans.add(TextSpan(text: text.substring(at, i)));
      final tap = TapGestureRecognizer()..onTap = () => LemmaChips.showWord(context, w);
      _taps.add(tap);
      spans.add(TextSpan(
        text: l.surface,
        recognizer: tap,
        style: const TextStyle(decoration: TextDecoration.underline, decorationColor: AppColors.aiLight, decorationThickness: 1.5),
      ));
      at = i + l.surface.length;
    }
    if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
    return Text.rich(TextSpan(style: widget.style, children: spans));
  }
}

/// 회화의 「누적 단어 포함」 — 켜면 앞 단계에서 배운 것으로 치는 낱말에도 밑줄을 긋고 누르면 단어창이 뜬다
/// (자주 쓰는 문장·앞 단계를 건너뛴 사람용, vi 12-02 구현을 옮김). 기본 꺼짐.
class CumWords {
  CumWords._();
  static const _key = 'show_cum_words';
  static final ValueNotifier<bool> show = ValueNotifier<bool>(false);
  static Future<void>? _loading;

  static Future<void> load() => _loading ??= () async {
        show.value = (await Prefs.getInstance()).getBool(_key) ?? false;
      }();

  static Future<void> toggle() async {
    show.value = !show.value;
    await (await Prefs.getInstance()).setBool(_key, show.value);
  }
}
