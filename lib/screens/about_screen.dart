import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/l10n.dart';
import '../core/level_labels.dart';
import '../core/platform.dart';
import '../core/theme.dart';
import '../widgets/spanish_decor.dart';

/// 앱 소개 — 이 앱의 뼈대인 **절벽구간**을 설명한다(일본어앱 2026-11-07 구조, 문자 기준은 터키어에 해당 없음).
/// 말뭉치 제공처·작품 이름은 적지 않는다(공개 저장소 규칙).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  // 누적 55/60/70/80% 에 처음 닿는 순위. R5 는 2,000위에서 끊음(2,000위 누적 약 90%).
  static const cliffs = [128, 457, 1317, 1699]; // L0~L3 끝(확정 12-01, tools/build_cliff_words.py 와 같게)
  static const cap = 2308; // L4 끝

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cal,
      appBar: AppBar(
        title: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(tr('앱 소개')),
          Text(tr('절벽구간 — 이 앱이 단어를 나누는 기준'), style: const TextStyle(color: AppColors.tintaLight, fontSize: 10)),
        ]),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 24 + bottomInset(context)),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.calDeep, border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(8)),
            child: Text(
              tr('튀르키예어 영화·드라마 대사에서 자주 나오는 말은 아주 적습니다. 처음 128개가 대사의 60%를 차지하고, 457개면 82%입니다. 그 뒤로는 단어를 아무리 더 외워도 들리는 비율이 조금씩만 오릅니다 — 이 급한 경사를 「절벽」이라 부르고, 절벽이 끝나는 자리마다 구간(L0~L4)을 나눕니다.'),
              style: const TextStyle(color: AppColors.tinta, fontSize: 14, height: 1.6),
            ),
          ),
          const SizedBox(height: 18),
          _H(tr('1. 단어 기준')),
          const _CliffTable(),
          const SizedBox(height: 18),
          _H(tr('2. 산출 방식')),
          _P(tr('말뭉치 — 영화·드라마 대사 자막의 빈도 자료(낱말 약 2.2억 개). 숫자·기호는 뺐습니다.')),
          _P(tr('빈도 — 각 단어의 등장 횟수 ÷ 전체 등장 횟수. 가중치 없음.')),
          _P(tr('구간 — L0 는 전체 대사의 60%에 처음 닿는 순위까지. L1 은 L0 를 뺀 나머지의 55%, L2·L3·L4 는 L0·L1 을 뺀 나머지의 60%·70%·80%에 닿는 순위까지입니다. 낱말은 기본형과 접미사를 각각 하나로 셉니다.')),
          const SizedBox(height: 18),
          _H(tr('3. 앱에서 쓰는 곳')),
          _P(tr('절벽 단어 — L0→L4 순서로 20어씩 한 단원. 접미사는 「접미사」 묶음에 따로 모았습니다. 「회화 단어 포함」을 누르면 회화에 나오지만 2,308위 밖인 단어가 「회화」 구간으로 뒤에 붙습니다.')),
          _P(tr('회화 — 문장의 밑줄 친 낱말을 누르면 단어창이 열립니다. 단어장의 순위와 뜻이 함께 나옵니다.')),
          const SizedBox(height: 24),
          const BandDivider(),
          const SizedBox(height: 10),
          Center(child: Text(tr('절벽구간 · 단어 2026-11-03'), style: const TextStyle(color: AppColors.tintaLight, fontSize: 11, letterSpacing: 2))),
        ],
      ),
    );
  }
}

class _H extends StatelessWidget {
  final String text;
  const _H(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(color: AppColors.tinta, fontSize: 16, fontWeight: FontWeight.w800)),
      );
}

class _P extends StatelessWidget {
  final String text;
  const _P(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: const TextStyle(color: AppColors.tintaLight, fontSize: 13, height: 1.55)),
      );
}

/// 구간표 — 5줄(L0~L4): 순위 범위 · 개수 · 누적 %. 막대는 구간 등폭 5칸.
class _CliffTable extends StatelessWidget {
  const _CliffTable();

  static const _pct = ['60%', '82%', '93%', '95%'];
  static const _colors = [AppColors.beni, AppColors.beniLight, AppColors.mar, AppColors.matcha, AppColors.muted];

  @override
  Widget build(BuildContext context) {
    final rows = <(String, String, int, String)>[];
    var prev = 0;
    for (var i = 0; i < 4; i++) {
      final end = AboutScreen.cliffs[i];
      rows.add((kCliffNames[i], '${prev + 1}-$end', end - prev, trf('누적 {0}', [_pct[i]])));
      prev = end;
    }
    rows.add((kCliffNames[4], '${prev + 1}-${AboutScreen.cap}', AboutScreen.cap - prev, trf('누적 {0}', ['96%'])));
    return Container(
      decoration: BoxDecoration(border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(8)),
      child: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
          child: Row(children: [
            for (var i = 0; i < 5; i++)
              Expanded(
                child: Container(
                  height: 10,
                  margin: EdgeInsets.only(right: i < 4 ? 2 : 0),
                  decoration: BoxDecoration(color: _colors[i], borderRadius: BorderRadius.circular(2)),
                ),
              ),
          ]),
        ),
        for (var i = 0; i < rows.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.line, width: 0.6))),
            child: Row(children: [
              Container(
                width: 30,
                padding: const EdgeInsets.symmetric(vertical: 2),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: _colors[i], borderRadius: BorderRadius.circular(2)),
                child: Text(rows[i].$1, style: const TextStyle(color: AppColors.cal, fontSize: 10, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(rows[i].$2, style: const TextStyle(color: AppColors.tinta, fontSize: 13, fontWeight: FontWeight.w700))),
              SizedBox(width: 56, child: Text(trf('{0}개', [rows[i].$3]), textAlign: TextAlign.right, style: const TextStyle(color: AppColors.tintaLight, fontSize: 12))),
              SizedBox(
                width: 84,
                child: Text(rows[i].$4, textAlign: TextAlign.right, style: const TextStyle(color: AppColors.tinta, fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
          child: Text(
            tr('낱말은 기본형 1개 = 1개(동사는 -mak/-mek), 접미사는 형태마다 따로 1개입니다. L3 은 2,000위에서 끊습니다.'),
            style: const TextStyle(color: AppColors.tintaLight, fontSize: 11, height: 1.5),
          ),
        ),
      ]),
    );
  }
}
