import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkish_universe/core/prefs.dart';
import 'package:turkish_universe/data/db/app_database.dart';
import 'package:turkish_universe/data/db/seed_loader.dart';
import 'package:turkish_universe/services/memorized_store.dart';

/// 업데이트로 회화 자료를 다시 채워도 학습 기록은 같은 문장에 남아야 한다(사용자 결정 2026-12-26).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('회화를 다시 채워도 학습 기록이 같은 문장에 남고, 없어진 문장의 기록만 지워진다', () async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final seed = SeedLoader(db);
    await seed.seedIfNeeded();
    final turns = await db.select(db.turns).get();
    expect(turns, isNotEmpty);

    final when = DateTime(2026, 11, 1);
    Future<void> learn(int id) => db.into(db.userProgress).insert(UserProgressCompanion.insert(
          turnId: Value(id),
          learned: const Value(true),
          favorite: const Value(true),
          lastReviewed: Value(when),
          reviewCount: const Value(5),
        ));
    Future<int> add(String level, String ep) => db.into(db.turns).insert(TurnsCompanion.insert(level: level, episodeId: Value(ep), num: 1, speaker: 'A', es: 'x'));

    final kept = turns[3];
    final fresh = await add('R0', 'new_ep'); // 새 회화 — 시딩 자료에는 없지만 남아야 한다
    final gone = await add('L1', 'removed_ep'); // 새 자료에서 없어진 옛 편
    for (final id in [kept.id, fresh, gone]) {
      await learn(id);
    }
    // 옛 자료처럼 글과 줄 하나를 달리해 둔다
    await (db.update(db.turns)..where((t) => t.id.equals(kept.id))).write(const TurnsCompanion(es: Value('old text')));
    await (db.delete(db.turns)..where((t) => t.id.equals(turns[5].id))).go();

    final prefs = await Prefs.getInstance();
    await prefs.setInt('turns_version', -1);
    await prefs.setInt('db_version', -1);
    await seed.seedIfNeeded();

    final after = await db.select(db.turns).get();
    expect(after.length, turns.length + 1);
    final same = after.singleWhere((r) => r.level == kept.level && r.episodeId == kept.episodeId && r.num == kept.num);
    expect(same.id, kept.id); // 말하기 기록(speak_best_<id>)도 이 번호로 남는다
    expect(same.es, kept.es);
    final p = {for (final r in await db.select(db.userProgress).get()) r.turnId: r};
    expect(p.keys.toSet(), {kept.id, fresh});
    expect(p[kept.id]!.learned, isTrue);
    expect(p[kept.id]!.favorite, isTrue);
    expect(p[kept.id]!.reviewCount, 5);
    expect(p[kept.id]!.lastReviewed, when);
    expect(prefs.getInt('turns_version'), (await SeedLoader.bundledVersion()).turns);
  });

  test('표기를 고친 낱말도 외운 표시가 남는다', () async {
    SharedPreferences.setMockInitialValues({'tr_memorized_words': <String>['hoşçakal', 'hala', 'herşey', 'su']});
    await MemorizedStore.load();
    expect(MemorizedStore.contains('hoşça kal'), isTrue);
    expect(MemorizedStore.contains('hâlâ'), isTrue);
    expect(MemorizedStore.contains('her şey'), isTrue);
    expect(MemorizedStore.contains('su'), isTrue);
  });
}
