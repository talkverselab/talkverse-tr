import '../core/embed_env.dart';
import 'dart:convert';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';
import 'package:flutter/services.dart' show rootBundle;

import '../core/theme.dart';
import '../data/db/app_database.dart';
import '../embed.dart';
import '../services/tts_service.dart';
import '../services/ko_reading.dart';
import '../widgets/spanish_decor.dart';
import 'sentence_flashcard_screen.dart';
import '../core/platform.dart';
import '../core/l10n.dart';
import '../services/usage.dart';
import '../data/entitlement.dart';
import '../services/dialogue_service.dart';

/// 에피소드/다이얼로그 메타 (Learn 탭·회화 허브·홈 공용).
class EpisodeMeta {
  final String level; // 'L1' | 'L2' | 'L3'
  final String id;
  final String title;
  final String emoji;
  const EpisodeMeta(this.level, this.id, this.title, this.emoji);
}

/// 화자 메타 (이름·성별) — TTS 보이스 선택용.
class SpeakerMeta {
  final String name;
  final String gender; // 'male' | 'female'
  const SpeakerMeta(this.name, this.gender);
}

/// L1~L3 JSON에서 에피소드 목록을 1회 로드해 공유.
class EpisodeCatalog {
  EpisodeCatalog._();
  static final EpisodeCatalog instance = EpisodeCatalog._();

  final Map<String, List<EpisodeMeta>> _byLevel = {};
  final Map<String, Map<String, SpeakerMeta>> _speakers = {};
  bool _loaded = false;

  static const List<String> levels = ['L1', 'L2', 'L3'];

  static Map<String, String> get levelLabels => {
    'L1': tr('L1 스토리 — 첫 만남'),
    'L2': tr('L2 일상 챗'),
    'L3': tr('L3 내러티브'),
  };

  List<EpisodeMeta> forLevel(String level) => _byLevel[level] ?? const [];
  List<EpisodeMeta> get all => levels.expand(forLevel).toList(growable: false);

  SpeakerMeta speaker(String level, String key) =>
      _speakers[level]?[key] ??
      SpeakerMeta(key, key == 'A' ? 'male' : 'female');

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    for (final level in levels) {
      try {
        final raw = await rootBundle.loadString(assetPath('assets/data/dialogues/$level.json'));
        final data = json.decode(raw) as Map<String, dynamic>;
        final units = (data['episodes'] as List?) ?? (data['dialogues'] as List?) ?? [];
        _byLevel[level] = [
          for (final e in units.whereType<Map>())
            if ((e['turns'] as List?)?.isNotEmpty ?? false)
              EpisodeMeta(
                level,
                e['id'] as String,
                e['title'] as String? ?? e['id'] as String,
                e['emoji'] as String? ?? '💬',
              ),
        ];
        final chars = (data['characters'] as Map?) ?? {};
        _speakers[level] = {
          for (final entry in chars.entries)
            '${entry.key}': SpeakerMeta(
              (entry.value as Map)['name'] as String? ?? '${entry.key}',
              (entry.value as Map)['gender'] as String? ?? 'female',
            ),
        };
      } catch (_) {
        _byLevel[level] = const [];
      }
    }
    try {
      await _loadNew();
    } catch (e) {
      debugPrint('EpisodeCatalog: new practice list failed $e'); // 옛 원고만으로 연다
    }
    _loaded = true;
  }

  // ── 새 회화(R0~R4) — 「문장 말하기」「문장 카드」「청크 검색」도 새 회화 문장을 쓰게(외부 리뷰 12-13) ──
  static const newLevels = ['R0', 'R1', 'R2', 'R3', 'R4'];
  final Set<String> _freeNew = {};

  /// 연습 화면 세 곳이 쓰는 목록 — 옛 원고 전부 + 새 회화 중 열 수 있는 편(무료 편, 이용권이 있으면 전부).
  /// [all] 은 「에피소드」 메뉴·홈이 그대로 쓴다(옛 원고만).
  List<EpisodeMeta> get practice => [
        ...all,
        for (final l in newLevels)
          for (final m in forLevel(l))
            if (Entitlement.premium || _freeNew.contains(m.id)) m,
      ];

  /// 새 회화를 목록에 올리고, 문장을 turns 표에 넣거나 바뀐 줄을 고친다(진도 기록은 줄 id 에 붙어 있어 지우지 않는다).
  /// 화자는 편마다 달라 `<편id>:<A|B>` 로 적고 [speaker] 가 그 편의 이름·성별을 돌려준다.
  Future<void> _loadNew() async {
    final svc = DialogueService.instance;
    await svc.ensureLoaded();
    final eps = [for (final d in svc.all) if (newLevels.contains(d.region) && d.turns.isNotEmpty) d];
    for (final l in newLevels) {
      _byLevel[l] = [for (final d in eps) if (d.region == l) EpisodeMeta(l, d.id, d.title, d.emoji)];
      _speakers[l] = {
        for (final d in eps)
          if (d.region == l)
            for (final sp in {for (final t in d.turns) t.speaker}) '${d.id}:$sp': SpeakerMeta(d.speakerName(sp), d.voiceGender(sp)),
      };
    }
    _freeNew
      ..clear()
      ..addAll([for (final d in eps) if (Entitlement.freeEpisode(d)) d.id]);
    final have = await (appDb.select(appDb.turns)..where((t) => t.level.isIn(newLevels))).get();
    final byKey = {for (final r in have) '${r.episodeId}#${r.num}': r};
    final ins = <TurnsCompanion>[];
    for (final d in eps) {
      for (final t in d.turns) {
        final sp = '${d.id}:${t.speaker}';
        final old = byKey['${d.id}#${t.num}'];
        if (old == null) {
          ins.add(TurnsCompanion.insert(level: d.region, episodeId: Value(d.id), num: t.num, speaker: sp, es: t.tl, rd: Value(t.rd), ko: Value(t.ko), note: Value(t.note)));
        } else if (old.es != t.tl || old.ko != t.ko || old.rd != t.rd || old.speaker != sp || old.level != d.region) {
          await (appDb.update(appDb.turns)..where((x) => x.id.equals(old.id)))
              .write(TurnsCompanion(level: Value(d.region), speaker: Value(sp), es: Value(t.tl), rd: Value(t.rd), ko: Value(t.ko), note: Value(t.note)));
        }
      }
    }
    if (ins.isNotEmpty) await appDb.batch((b) => b.insertAll(appDb.turns, ins));
  }
}

/// 에피소드 학습 화면 — 채팅 버블 + TTS + 턴별 학습 체크.
class EpisodeScreen extends StatefulWidget {
  final EpisodeMeta meta;
  const EpisodeScreen({super.key, required this.meta});

  @override
  State<EpisodeScreen> createState() => _EpisodeScreenState();
}

class _EpisodeScreenState extends State<EpisodeScreen> {
  List<TurnRow> _turns = const [];
  Set<int> _learned = {};
  bool _showKo = true;
  String? _speakingEs;

  @override
  void initState() {
    super.initState();
    Usage.dialogue('${widget.meta.level}_${widget.meta.id}'); // 옛 이야기 — 회화 편 id 와 같은 글자
    _load();
  }

  @override
  void dispose() {
    TtsService.instance.stop();
    super.dispose();
  }

  Future<void> _load() async {
    final turns = await (appDb.select(appDb.turns)
          ..where((t) => t.level.equals(widget.meta.level) & t.episodeId.equals(widget.meta.id))
          ..orderBy([(t) => OrderingTerm.asc(t.num)]))
        .get();
    final ids = turns.map((t) => t.id).toList();
    final progress = await (appDb.select(appDb.userProgress)
          ..where((p) => p.turnId.isIn(ids)))
        .get();
    if (!mounted) return;
    setState(() {
      _turns = turns;
      _learned = progress.where((p) => p.learned).map((p) => p.turnId).toSet();
    });
  }

  Future<void> _toggleLearned(TurnRow t) async {
    final now = !_learned.contains(t.id);
    await appDb.into(appDb.userProgress).insertOnConflictUpdate(
          UserProgressCompanion(
            turnId: Value(t.id),
            learned: Value(now),
            lastReviewed: Value(DateTime.now()),
          ),
        );
    setState(() {
      if (now) {
        _learned.add(t.id);
      } else {
        _learned.remove(t.id);
      }
    });
  }

  Future<void> _speak(TurnRow t) async {
    final sp = EpisodeCatalog.instance.speaker(t.level, t.speaker);
    setState(() => _speakingEs = t.es);
    await TtsService.instance.speakAs(t.es, gender: sp.gender);
    if (mounted) setState(() => _speakingEs = null);
  }

  @override
  Widget build(BuildContext context) {
    final total = _turns.length;
    final done = _turns.where((t) => _learned.contains(t.id)).length;
    return Scaffold(
      backgroundColor: AppColors.cal,
      appBar: AppBar(
        title: Text('${widget.meta.level} · ${tr(widget.meta.title)}'),
        actions: [
          IconButton(
            tooltip: tr('문장 카드로 연습'),
            icon: const Icon(Icons.style),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SentenceFlashcardScreen(
                  level: widget.meta.level, episodeId: widget.meta.id, title: widget.meta.title)),
            ),
          ),
          IconButton(
            tooltip: tr('한국어 번역 토글'),
            icon: Icon(_showKo ? Icons.translate : Icons.translate_outlined),
            onPressed: () => setState(() => _showKo = !_showKo),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: total == 0 ? 0 : done / total,
            backgroundColor: AppColors.gualda,
            color: AppColors.rojo,
            minHeight: 4,
          ),
        ),
      ),
      body: _turns.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: EdgeInsets.fromLTRB(12, 12, 12, 80 + bottomInset(context)),
              itemCount: _turns.length,
              itemBuilder: (context, i) {
                final t = _turns[i];
                return _EpisodeBubble(
                  turn: t,
                  speaker: EpisodeCatalog.instance.speaker(t.level, t.speaker),
                  showKo: _showKo,
                  learned: _learned.contains(t.id),
                  speaking: _speakingEs == t.es,
                  onSpeak: () => _speak(t),
                  onToggleLearned: () => _toggleLearned(t),
                );
              },
            ),
    );
  }
}

class _EpisodeBubble extends StatelessWidget {
  final TurnRow turn;
  final SpeakerMeta speaker;
  final bool showKo;
  final bool learned;
  final bool speaking;
  final VoidCallback onSpeak;
  final VoidCallback onToggleLearned;

  const _EpisodeBubble({
    required this.turn,
    required this.speaker,
    required this.showKo,
    required this.learned,
    required this.speaking,
    required this.onSpeak,
    required this.onToggleLearned,
  });

  @override
  Widget build(BuildContext context) {
    final isA = turn.speaker == 'A';
    final color = isA ? AppColors.mar : AppColors.rojo;
    final tags = turn.tagsJson == null
        ? const <String>[]
        : (json.decode(turn.tagsJson!) as List).map((e) => '$e').toList();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: isA ? MainAxisAlignment.start : MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isA) ...[
            TileBadge(text: speaker.name.substring(0, 1), size: 32, color: color),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: GestureDetector(
              onTap: onSpeak,
              onLongPress: onToggleLearned,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                decoration: BoxDecoration(
                  color: learned ? AppColors.calDeep : Colors.white,
                  border: Border.all(
                    color: speaking ? AppColors.rojo : color.withValues(alpha: 0.4),
                    width: speaking ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(14),
                    topRight: const Radius.circular(14),
                    bottomLeft: Radius.circular(isA ? 2 : 14),
                    bottomRight: Radius.circular(isA ? 14 : 2),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${turn.num}. ${speaker.name}',
                          style: TextStyle(
                            fontSize: 10,
                            color: color,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Icon(
                          speaking ? Icons.volume_up : Icons.volume_up_outlined,
                          size: 14,
                          color: speaking ? AppColors.gualdaDeep : AppColors.tintaLight,
                        ),
                        if (learned) ...[
                          const SizedBox(width: 6),
                          const Icon(Icons.check_circle, size: 14, color: AppColors.oliva),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      turn.es,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.tinta,
                        height: 1.35,
                      ),
                    ),
                    if ((turn.rd ?? '').isNotEmpty)
                      KoReadingText(turn.rd!,
                          style: const TextStyle(fontSize: 12, color: AppColors.rojoDeep)),
                    if (showKo && turn.ko != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        turn.ko!,
                        style: const TextStyle(fontSize: 13, color: AppColors.tintaLight),
                      ),
                    ],
                    if (turn.note != null && turn.note!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.gualda.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '✎ ${turn.note}',
                          style: const TextStyle(fontSize: 11, color: AppColors.tinta),
                        ),
                      ),
                    ],
                    if (tags.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 4,
                        runSpacing: 2,
                        children: [
                          for (final tag in tags)
                            Text(
                              '#$tag',
                              style: TextStyle(
                                fontSize: 10,
                                color: color.withValues(alpha: 0.8),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (!isA) ...[
            const SizedBox(width: 8),
            TileBadge(text: speaker.name.substring(0, 1), size: 32, color: color),
          ],
        ],
      ),
    );
  }
}
