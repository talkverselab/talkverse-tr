import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:turkish_universe/data/tr_affixes.dart';
import 'package:turkish_universe/services/learner_prefs.dart';
import 'package:turkish_universe/widgets/affix_sheet.dart';
import 'package:flutter/material.dart';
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
  setUpAll(() async {
    // 앱 안에는 문법이 한 스텝뿐이라 무료 한도를 0 으로 내려(서버 판 흉내) 잠긴 스텝을 만든다
    SharedPreferences.setMockInitialValues({'curriculum_content': '{"rev": 999999, "freeSteps": 0}'});
    appDb = AppDatabase.forTesting(NativeDatabase.memory());
    await SeedLoader(appDb).seedIfNeeded();
  });
  tearDown(() => Account.entitlements.value = const []);
  tearDownAll(() => appDb.close());

  test('이용권이 없으면 무료 편만, 사면 전부, 끝나면 다시 무료 편만', () async {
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

  test('접사 예문: 이용권이 없으면 열린 편의 문장만, 있으면 전부', () async {
    final c = AffixCorpus.instance;
    await c.ensureLoaded();
    bool shut(AffixExample e) => e.dialogue != null && !Entitlement.freeEpisode(e.dialogue!);
    final open = c.all;
    expect(open, isNotEmpty);
    expect(open.where(shut), isEmpty);
    for (final a in kTrAffixes) {
      expect(c.examplesOf(a.id).where(shut), isEmpty, reason: a.id);
      expect(c.count(a.id), c.examplesOf(a.id).length);
    }
    Account.entitlements.value = const ['tr'];
    expect(c.all.length, greaterThan(open.length));
    Account.entitlements.value = const [];
    expect(c.all.length, open.length);
  });

  testWidgets('예문이 없는 접사는 설명만 보인다', (t) async {
    const none = Affix('zz', AffixKind.kase, '시험 접사', '-시험', ['시험'], {}, '설명 글');
    await t.runAsync(AffixCorpus.instance.ensureLoaded);
    await t.pumpWidget(const MaterialApp(home: Scaffold(body: AffixSheet(affix: none))));
    await t.pump(const Duration(seconds: 1));
    expect(find.text('설명 글'), findsOneWidget);
    expect(find.textContaining('예문'), findsNothing);
    expect(find.textContaining('아직 앱 문장에는'), findsNothing);
  });

  test('찾기·카드의 글에 {name} 같은 자리가 남지 않고, 이름을 바꾸면 따라간다', () async {
    addTearDown(() => LearnerPrefs.name.value = '');
    Account.entitlements.value = const ['tr'];
    final svc = ChunkIndexService.instance;
    LearnerPrefs.name.value = 'Zorro';
    await svc.ensureLoaded();
    final rows = await appDb.select(appDb.turns).get();
    expect(rows.where((t) => t.es.contains('{name}')), isNotEmpty);
    for (final t in rows) {
      expect('${t.tlShown}${t.rdShown}${t.koShown}${t.noteShown}', isNot(contains('{')));
    }
    for (final s in svc.all) {
      expect('${s.tl}${s.rd}${s.koShown}', isNot(contains('{')));
    }
    expect(svc.search('Zorro'), isNotEmpty);
    LearnerPrefs.name.value = 'Minsu';
    await svc.ensureLoaded();
    expect(svc.search('Zorro'), isEmpty);
    expect(svc.search('Minsu'), isNotEmpty);
    for (final e in AffixCorpus.instance.all) {
      expect('${e.tlShown}${e.koShown}', isNot(contains('{')));
    }
  });
}
