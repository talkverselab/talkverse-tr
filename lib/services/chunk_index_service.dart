import '../data/db/app_database.dart' show TurnRow;
import '../data/entitlement.dart';
import '../embed.dart';
import '../screens/episode_screen.dart';
import '../screens/grammar_lesson_screen.dart';
import 'curriculum.dart' show CurriculumContent;
import 'learner_prefs.dart';
import 'speak_match.dart';
import 'turn_lines.dart';
import '../core/l10n.dart';

/// 검색 대상 문장 — 회화 턴 + 문법 예문.
class IndexedSentence {
  final String tl; // 대상어
  final String rd; // 한글 독음
  final String ko; // 뜻 — 번역을 찾는 열쇠라 `{name}` 자리가 그대로 있다. 보일 때는 [koShown]
  String get koShown => LearnerPrefs.fill(ko, 'ko');
  final String source; // '회화 · 제목' | '문법 · 강의'
  final String gender; // TTS 음성
  final TurnRow? row; // 회화 줄이면 DB 의 그 줄(문법 예문은 null)
  const IndexedSentence(this.tl, this.rd, this.ko, this.source, this.gender, {this.row});
}

/// 청크 = 단어 1개 또는 이어진 단어 2~3개. 검색어가 들어간 청크별로 문장을 모은다.
class ChunkHit {
  final String chunk;
  final List<IndexedSentence> sentences;
  const ChunkHit(this.chunk, this.sentences);
}

/// 전 문장 청크 역인덱스 (언어 중립 — 띄어쓰기 단위).
class ChunkIndexService {
  ChunkIndexService._();
  static final ChunkIndexService instance = ChunkIndexService._();

  final List<IndexedSentence> _all = [];
  final Map<String, Set<int>> _index = {}; // 정규화 청크 → 문장 번호
  final Map<String, Map<String, int>> _surface = {}; // 정규화 청크 → 원형 빈도
  Object? _loadedFor; // 모을 때의 이용권·학습자 이름·성별 — 바뀌면 다시 모은다(2026-12-29)

  List<IndexedSentence> get all => _all;

  Future<void> ensureLoaded() async {
    final premium = Entitlement.premium;
    final at = (premium, LearnerPrefs.name.value, LearnerPrefs.isFemale);
    if (_loadedFor == at) return;
    await EpisodeCatalog.instance.ensureLoaded();
    // 옛 원고 + 새 회화(R0~R4) 중 열 수 있는 편(외부 리뷰 12-13 — 옛 5편만 찾히던 것)
    final titles = {
      for (final m in EpisodeCatalog.instance.practice) '${m.level}/${m.id}': m.title,
    };
    final turns = await appDb.select(appDb.turns).get();
    await CurriculumContent.loadLimits();
    final lessons = await GrammarLesson.loadAll();
    _all.clear();
    _index.clear();
    _surface.clear();
    _shownFor = null;
    for (final t in turns) {
      if (!titles.containsKey('${t.level}/${t.episodeId}')) continue;
      _add(IndexedSentence(
        t.tlShown,
        t.rdShown,
        t.ko ?? '',
        trf('회화 · {0}', [tr(titles['${t.level}/${t.episodeId}'] ?? t.level)]),
        EpisodeCatalog.instance.speaker(t.level, t.speaker).gender,
        row: t,
      ));
    }
    for (final (i, l) in lessons.indexed) {
      if (!premium && i >= CurriculumContent.freeSteps) break; // 잠긴 스텝의 예문은 넣지 않는다(문법 목록과 같은 판정)
      for (final p in l.patterns) {
        for (final ex in (p['examples'] as List? ?? const []).whereType<Map>()) {
          final tl = '${ex['tl'] ?? ''}';
          if (tl.isEmpty) continue;
          _add(IndexedSentence(tl, '${ex['rd'] ?? ''}', '${ex['ko'] ?? ''}',
              trf('문법 · {0}', [tr(l.title)]), 'female'));
        }
      }
    }
    _loadedFor = at;
  }

  static final _wordRe = RegExp(r"[\p{L}\p{M}\p{N}'’-]+", unicode: true);

  void _add(IndexedSentence s) {
    final idx = _all.length;
    _all.add(s);
    final raw = _wordRe.allMatches(s.tl).map((m) => m.group(0)!).toList();
    for (var n = 1; n <= 3; n++) {
      for (var i = 0; i + n <= raw.length; i++) {
        final surface = raw.sublist(i, i + n).join(' ');
        final key = _norm(surface);
        if (key.isEmpty) continue;
        _index.putIfAbsent(key, () => {}).add(idx);
        final sf = _surface.putIfAbsent(key, () => {});
        sf[surface] = (sf[surface] ?? 0) + 1;
      }
    }
  }

  static String _norm(String s) => SpeakMatch.words(s).join(' ');

  static bool _hasHangul(String s) => RegExp(r'[가-힣]').hasMatch(s);

  String _display(String key) {
    final sf = _surface[key];
    if (sf == null || sf.isEmpty) return key;
    return (sf.entries.toList()..sort((a, b) => b.value.compareTo(a.value))).first.key;
  }

  /// 자주 나오는 단어 (검색 전 추천 칩).
  List<String> topWords(int n) {
    final singles = _index.entries.where((e) => !e.key.contains(' ') && e.key.length > 1).toList()
      ..sort((a, b) => b.value.length.compareTo(a.value.length));
    return [for (final e in singles.take(n)) _display(e.key)];
  }

  List<ChunkHit> search(String query) {
    final q = query.trim();
    if (q.isEmpty) return const [];
    // 한글 → 뜻·독음에서 찾는다.
    if (_hasHangul(q)) {
      final hits = [
        for (final s in _all)
          if (s.ko.contains(q) || s.rd.contains(q)) s,
      ];
      return hits.isEmpty ? const [] : [ChunkHit(q, hits)];
    }
    final nq = _norm(q);
    final keys = (nq.isEmpty ? const <String>[] : _index.keys.where((k) => k.contains(nq))).toList()
      ..sort((a, b) {
        final ea = a == nq ? 0 : (a.startsWith(nq) ? 1 : 2);
        final eb = b == nq ? 0 : (b.startsWith(nq) ? 1 : 2);
        if (ea != eb) return ea.compareTo(eb);
        final c = _index[b]!.length.compareTo(_index[a]!.length);
        return c != 0 ? c : a.length.compareTo(b.length);
      });
    final byMeaning = _byMeaning(q);
    return [
      for (final k in keys.take(40))
        ChunkHit(_display(k), [for (final i in _index[k]!) _all[i]]),
      if (byMeaning.isNotEmpty) ChunkHit(q, byMeaning),
    ];
  }

  List<String> _shown = const []; // [_all] 과 같은 차례, 화면 언어로 옮긴 뜻(소문자)
  Object? _shownFor;

  /// 화면에 보이는 뜻(고른 화면 언어)에서도 찾는다 — 터키어 청크 뒤에 한 묶음으로 붙인다(uk 12-26).
  List<IndexedSentence> _byMeaning(String q) {
    if (UiLang.code == 'ko' || RegExp(r'^[A-Za-z]$').hasMatch(q)) return const [];
    final at = (UiLang.code, UiLang.contentRev.value, _all.length);
    if (_shownFor != at) {
      _shown = [for (final s in _all) UiLang.tr(s.ko).toLowerCase()];
      _shownFor = at;
    }
    final lq = q.toLowerCase();
    return [for (var i = 0; i < _all.length; i++) if (_shown[i].contains(lq)) _all[i]];
  }
}
