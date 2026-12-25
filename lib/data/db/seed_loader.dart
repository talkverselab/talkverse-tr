import '../../core/embed_env.dart';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../../core/prefs.dart';
import '../../services/script_sync.dart';

import 'app_database.dart';

class SeedLoader {
  /// DB 업데이트 번호 — 번들 `assets/data/version.json` 이 기준(일본어앱 2026-11-04 방식, 옛 `words_seeded_vN` 키 폐지).
  /// - `db`: 단어·동사 표 번호. 저장 번호와 다르면 두 표를 비우고 다시 채운다(학습 기록과 무관).
  /// - `turns`: 회화 턴 표 번호. 회화 데이터가 바뀔 때만 따로 올린다. 학습 기록은 [_seedTurns] 가 지킨다(2026-12-26).
  ///   옛 키 `db_seeded_v2` 로 이미 턴이 들어간 폰은 지금 번호를 그대로 저장한다.
  static const _kDbVersion = 'db_version';
  static const _kTurnsVersion = 'turns_version';
  static const _kLegacySeeded = 'db_seeded_v2';

  final AppDatabase db;
  SeedLoader(this.db);

  Future<void> seedIfNeeded() async {
    final prefs = await Prefs.getInstance();
    final v = await bundledVersion();
    await seedWordsIfChanged();
    if (prefs.getInt(_kDbVersion) != v.db) {
      await db.delete(db.verbs).go();
      await _seedVerbs();
      await prefs.setInt(_kDbVersion, v.db);
    }
    final storedTurns = prefs.getInt(_kTurnsVersion) ?? (prefs.getBool(_kLegacySeeded) == true ? v.turns : null);
    if (storedTurns != v.turns && !await _seedTurns()) return; // 못 읽었으면 번호를 적지 않고 다음에 다시
    await prefs.setInt(_kTurnsVersion, v.turns);
  }

  static Future<({int db, int turns})> bundledVersion() async {
    try {
      final j = json.decode(await rootBundle.loadString(assetPath('assets/data/version.json'))) as Map<String, dynamic>;
      return (db: (j['db'] as num).toInt(), turns: (j['turns'] as num? ?? 1).toInt());
    } catch (_) {
      return (db: 0, turns: 0);
    }
  }

  static String? _s(dynamic v) {
    final t = '$v'.trim();
    return t.isEmpty ? null : t;
  }

  /// 앱에 보이지 않게 할 비속어(12+ 등급) — 단어표에서는 region x(제외)로 표시돼 있고, 여기는 옛 표를 위한 안전망.
  static const kWordBlocklist = {'sikmek', 'bok', 'orospu', 'piç', 'am', 'göt', 'sürtük', 'kaltak'};

  static const _kWordsSha = 'cliff_words_sha';

  /// 절벽 단어표가 바뀌었으면(새 빌드·서버 원고) 단어 표를 다시 채운다 — 외운 낱말 기록은 낱말 글자로 따로 저장돼 그대로 남는다.
  /// 앱 시작 때와 서버 원고를 받은 뒤에 부른다.
  Future<bool> seedWordsIfChanged() async {
    final String raw;
    try {
      raw = await ScriptSync.instance.load('cliff/words_tr.json');
    } catch (_) {
      return false;
    }
    final sha = sha1.convert(utf8.encode(raw)).toString();
    final prefs = await Prefs.getInstance();
    if (prefs.getString(_kWordsSha) == sha && await wordCount() > 0) return false;
    if (!await _seedWords(raw)) return false;
    await prefs.setString(_kWordsSha, sha);
    return true;
  }

  /// 단어표 `assets/data/cliff/words_tr.json`(원본 = tools/build_cliff_words.py) → words 표.
  /// region: R1~R5 = L0~L4 · conv = 회화에만 나오는 말 · x = 「○○로 제외」(표에는 두고 앱에는 안 넣음).
  Future<bool> _seedWords([String? raw]) async {
    final List rows;
    try {
      raw ??= await ScriptSync.instance.load('cliff/words_tr.json');
      rows = (json.decode(raw) as Map)['words'] as List;
    } catch (_) {
      return false;
    }
    final batch = <Insertable<WordRow>>[];
    for (final r in rows.whereType<Map>()) {
      final word = '${r['word'] ?? ''}', region = '${r['region'] ?? ''}';
      if (word.isEmpty || region == 'x' || kWordBlocklist.contains(word)) continue; // 제외 낱말·비속어는 단어 화면·퀴즈에 안 나온다(12+)
      batch.add(WordsCompanion.insert(
        rank: Value((r['rank'] as num?)?.toInt() ?? 0),
        word: word,
        pos: Value(_s(r['pos'] ?? '')),
        gender: Value(_s(r['gender'] ?? '')),
        meaningKo: Value(_s(r['ko'] ?? '')),
        region: Value(_s(region)),
      ));
    }
    if (batch.isEmpty) return false;
    // 목록 길이가 바뀌어도 옛 줄이 남지 않게 비우고 넣는다
    // 앱을 연 뒤에 뒤에서 돌 수도 있어, 빈 표가 보이지 않게 한 묶음으로 바꾼다
    await db.transaction(() async {
      await db.delete(db.words).go();
      await db.batch((b) => b.insertAllOnConflictUpdate(db.words, batch));
    });
    return true;
  }

  Future<void> _seedVerbs() async {
    final Map<String, dynamic> data;
    try {
      final raw = await rootBundle.loadString(assetPath('assets/data/grammar/verbs_core.json'));
      data = json.decode(raw) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    final verbs = (data['verbs'] as List?) ?? [];
    final batch = <Insertable<VerbRow>>[];
    for (final v in verbs.whereType<Map>()) {
      batch.add(VerbsCompanion.insert(
        infinitive: v['inf'] as String,
        group: v['group'] as String,
        meaningKo: Value(v['ko'] as String?),
        rank: Value(v['rank'] as int?),
        presentJson: Value(v['present'] != null ? json.encode(v['present']) : null),
        preteriteJson: Value(v['preterite'] != null ? json.encode(v['preterite']) : null),
      ));
    }
    await db.batch((b) => b.insertAllOnConflictUpdate(db.verbs, batch));
  }

  static const _seedLevels = ['L1', 'L2', 'L3'];

  /// L1~L3 전체 턴 시딩. 'episodes' 또는 'dialogues' 키 사용.
  ///
  /// 학습 기록(user_progress · `speak_best_<턴 id>`)은 턴 id 에 묶여 있다. 그래서 (단계·편·턴 번호)가 같은 줄은
  /// **id 를 그대로 두고 글만 바꾸고**, 없어진 줄과 그 기록만 지운다(사용자 결정 2026-12-26 — 업데이트로 기록이 사라지지 않게).
  /// 새 회화(R0~R4) 줄은 EpisodeCatalog 가 넣는 것이라 여기서 건드리지 않는다.
  Future<bool> _seedTurns() async {
    final batch = <TurnsCompanion>[];
    for (final level in _seedLevels) {
      final Map<String, dynamic> data;
      try {
        final raw = await rootBundle.loadString(assetPath('assets/data/dialogues/$level.json'));
        data = json.decode(raw) as Map<String, dynamic>;
      } catch (_) {
        continue;
      }
      final variety = (data['variety'] as String?) ?? 'es_ES';
      final units = (data['episodes'] as List?) ?? (data['dialogues'] as List?) ?? [];
      for (final ep in units) {
        final epMap = ep as Map<String, dynamic>;
        final epId = epMap['id'] as String?;
        final turns = (epMap['turns'] as List?) ?? [];
        for (final t in turns) {
          final m = t as Map<String, dynamic>;
          batch.add(TurnsCompanion.insert(
            level: level,
            variety: Value(variety),
            episodeId: Value(epId),
            num: m['num'] as int,
            speaker: m['speaker'] as String,
            es: m['es'] as String,
            rd: Value(m['rd'] as String?),
            ko: Value(m['ko'] as String?),
            note: Value(m['note'] as String?),
            tagsJson: Value(m['tags'] != null ? json.encode(m['tags']) : null),
          ));
        }
      }
    }
    if (batch.isEmpty) return false;
    // 한 트랜잭션 — 중간에 앱이 꺼져도 옛 줄과 기록이 그대로 남는다
    await db.transaction(() async {
      final gone = {
        for (final t in await (db.select(db.turns)..where((t) => t.level.isIn(_seedLevels))).get()) (t.level, t.episodeId, t.num): t.id,
      };
      final rows = <TurnsCompanion>[];
      for (final t in batch) {
        final id = gone.remove((t.level.value, t.episodeId.value, t.num.value));
        rows.add(id == null ? t : t.copyWith(id: Value(id)));
      }
      final goneIds = gone.values.toList();
      await db.batch((b) {
        b.deleteWhere(db.userProgress, (p) => p.turnId.isIn(goneIds));
        b.deleteWhere(db.turns, (t) => t.id.isIn(goneIds));
        b.insertAllOnConflictUpdate(db.turns, rows);
      });
    });
    return true;
  }

  Future<int> turnCount() => db.turns.count().getSingle();
  Future<int> verbCount() => db.verbs.count().getSingle();
  Future<int> wordCount() => db.words.count().getSingle();
}
