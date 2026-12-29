import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turkish_universe/data/account.dart';
import 'package:turkish_universe/data/db/app_database.dart';
import 'package:turkish_universe/data/db/seed_loader.dart';
import 'package:turkish_universe/data/entitlement.dart';
import 'package:turkish_universe/embed.dart';
import 'package:turkish_universe/screens/grammar_lesson_screen.dart';
import 'package:turkish_universe/services/chunk_index_service.dart';
import 'package:turkish_universe/services/curriculum.dart';
import 'package:turkish_universe/services/dialogue_service.dart';
import 'package:turkish_universe/services/turn_lines.dart';

/// 잠긴 회화의 문장이 청크 검색으로 새지 않고, 이용권이 바뀌면 바로 따라간다(2026-12-29).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('이용권이 없으면 무료 편만, 사면 전부, 끝나면 다시 무료 편만', () async {
    // 앱 안에는 문법이 한 스텝뿐이라 무료 한도를 0 으로 내려(서버 판 흉내) 잠긴 스텝을 만든다
    SharedPreferences.setMockInitialValues({'curriculum_content': '{"rev": 999999, "freeSteps": 0}'});
    appDb = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(appDb.close);
    addTearDown(() => Account.entitlements.value = const []);
    await SeedLoader(appDb).seedIfNeeded();
    final svc = ChunkIndexService.instance;
    List<TurnRow> rows() => [for (final s in svc.all) ?s.row];

    await svc.ensureLoaded();
    final free = rows();
    expect(free, isNotEmpty);
    expect(free.where((t) => dialogueOfRow(t) == null), isEmpty); // 녹음을 찾을 편이 모두 이어진다(옛 이야기 포함)
    expect(free.where((t) => !Entitlement.freeEpisode(dialogueOfRow(t)!)), isEmpty);

    // 문법 예문도 무료 스텝까지만
    final lessons = await GrammarLesson.loadAll();
    int examples(Iterable<GrammarLesson> l) => l.fold(0, (n, x) => n + x.exampleCount);
    int grammar() => svc.all.where((s) => s.row == null).length;
    expect(lessons.length, greaterThan(CurriculumContent.freeSteps));
    expect(grammar(), examples(lessons.take(CurriculumContent.freeSteps)));

    // 회화 첫 화면 카드
    final all = DialogueService.instance.all;
    final shut = all.firstWhere((d) => !Entitlement.freeEpisode(d));
    expect(Entitlement.freeEpisode(Entitlement.cardDialogue(all, shut.id, shut.region)!), isTrue);
    for (final r in DialogueService.instance.regions) {
      expect(Entitlement.freeEpisode(Entitlement.cardDialogue(all, null, r)!), isTrue, reason: r);
    }

    Account.entitlements.value = const ['tr'];
    expect(Entitlement.cardDialogue(all, shut.id, shut.region)!.id, shut.id);
    await svc.ensureLoaded();
    expect(grammar(), examples(lessons));
    expect(rows().length, greaterThan(free.length));

    Account.entitlements.value = const [];
    await svc.ensureLoaded();
    expect(rows().length, free.length);
  });
}
