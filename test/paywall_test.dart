import 'package:turkish_universe/services/dialogue_service.dart';
import 'dart:io';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:turkish_universe/data/entitlement.dart';
import 'package:turkish_universe/data/purchase.dart';
import 'package:turkish_universe/screens/sense_course_screen.dart';
import 'package:turkish_universe/services/curriculum.dart';

/// 이용권 잠금 경계(PAYWALL_SPEC §2, 2026-11-23) — 1단계 열림 · 2단계 잠김 · 이용권 있으면 열림.
void main() {
  tearDown(() => Purchase.owned.value = const {});

  test('커리큘럼 단계 — 서버 free 가 없으면 1단계만 무료, 있으면 서버 값', () {
    expect(CStage.fromJson({'n': 1}).free, isTrue);
    expect(CStage.fromJson({'n': 2}).free, isFalse);
    expect(CStage.fromJson({'n': 2, 'free': true}).free, isTrue);
    expect(CStage.fromJson({'n': 1, 'free': false}).free, isFalse);
  });

  test('회화 — 편 파일의 free 표시와 옛 이야기 L1 만 무료(L1 절반 · L2~L4 다섯 편씩)', () {
    Dialogue ep(String region, [bool free = false]) => DialogueService.fromEpisode({'id': 'x', 'region': region, if (free) 'free': true});
    expect(Entitlement.freeEpisode(ep('R0', true)), isTrue);
    expect(Entitlement.freeEpisode(ep('R1')), isFalse);
    expect(Entitlement.freeEpisode(ep('R2', true)), isTrue);
    expect(Entitlement.freeEpisode(ep('R3')), isFalse);
    expect(Entitlement.freeEpisode(ep('L1')), isTrue);
  });

  test('무료 편 수 — L1(R0·R1) 18 · L2 5 · L3 5, 목록 파일과 편 파일이 같음', () {
    final want = (json.decode(File('data/review/free_episodes_tr.json').readAsStringSync()) as Map)..remove('_');
    expect({for (final e in want.entries) e.key: (e.value as List).length}, {'L1': 18, 'L2': 5, 'L3': 5});
    final marked = <String>{
      for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => RegExp(r'/R\d/').hasMatch(f.path) && f.path.endsWith('.json')))
        // 묶음 태그 편(토크버스 필수 회화 tv_01~05, 12-14)은 묶음째 무료라 레벨별 무료 목록과 따로 센다
        if ((json.decode(f.readAsStringSync()) as Map)['free'] == true && (json.decode(f.readAsStringSync()) as Map)['series'] == null) '${(json.decode(f.readAsStringSync()) as Map)['id']}',
    };
    expect(marked, {for (final v in want.values) ...(v as List).cast<String>()});
  });

  test('토크버스 필수 회화 — 묶음 편은 모두 무료', () {
    final tv = [
      for (final f in Directory('assets/data/dialogues').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json')))
        if (f.path.contains('/R') && (json.decode(f.readAsStringSync()) as Map)['series'] != null) json.decode(f.readAsStringSync()) as Map,
    ];
    expect(tv.length, greaterThanOrEqualTo(5));
    expect(tv.every((d) => d['free'] == true), isTrue);
  });

  test('이용권 — lang_tr_* 또는 all_* 가 유효하면 열림, 다른 언어 것·만료된 것은 아님', () {
    expect(Entitlement.premium, isFalse);
    Purchase.owned.value = {'lang_ja_life': 0};
    expect(Entitlement.premium, isFalse);
    Purchase.owned.value = {'lang_tr_1m': DateTime.now().subtract(const Duration(days: 1)).millisecondsSinceEpoch};
    expect(Entitlement.premium, isFalse);
    Purchase.owned.value = {'lang_tr_1y': DateTime.now().add(const Duration(days: 30)).millisecondsSinceEpoch};
    expect(Entitlement.premium, isTrue);
    Purchase.owned.value = {'all_life': 0};
    expect(Entitlement.premium, isTrue);
  });

  test('언어감각 — freeSenseLevels(기본 5)급까지 무료', () {
    final d = {
      'levels': [
        {'id': 'L1', 'lessons': [{'id': 'a'}, {'id': 'b'}]},
        {'id': 'L2', 'lessons': [{'id': 'c'}]},
      ],
    };
    expect(CurriculumContent.freeSenseLevels, 5);
    CurriculumContent.freeSenseLevels = 1;
    expect(SenseCourse.freeAt(d, 0), isTrue);
    expect(SenseCourse.freeAt(d, 1), isTrue);
    expect(SenseCourse.freeAt(d, 2), isFalse);
    CurriculumContent.freeSenseLevels = 2;
    expect(SenseCourse.freeAt(d, 2), isTrue);
    CurriculumContent.freeSenseLevels = 5;
  });
}
