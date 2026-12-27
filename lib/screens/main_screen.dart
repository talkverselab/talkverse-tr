import 'package:flutter/material.dart' hide Text;
import 'package:flutter/material.dart' as m show Text;
import '../core/tr_text.dart';

import '../core/pane.dart';
import '../core/theme.dart';
import '../embed.dart';
import '../widgets/spanish_decor.dart';
import 'chunk_search_screen.dart';
import 'affix_screens.dart';
import 'alphabet_screen.dart';
import 'sense_course_screen.dart';
import 'about_screen.dart';
import 'conversation_screen.dart';
import 'curriculum_screen.dart';
import 'l0_course_screen.dart';
import 'custom_script_screen.dart';
import 'dialogue_screen.dart';
import 'episode_screen.dart';
import 'grammar_lesson_screen.dart';
import 'profile_screen.dart';
import 'sentence_flashcard_screen.dart';
import 'speaking_practice_screen.dart';
import 'progress_screen.dart';
import 'topic_vocab_screen.dart';
import 'word_flashcard_screen.dart';
import 'word_freq_screen.dart';
import '../core/l10n.dart';
import '../services/curriculum.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  static const List<Widget> _screens = [
    HomeScreen(),
    ProgressScreen(),
    ProfileScreen(),
  ];

  static List<NavigationDestination> get _tabs => [
    NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: tr('홈')),
    NavigationDestination(icon: Icon(Icons.bar_chart_outlined), selectedIcon: Icon(Icons.bar_chart), label: tr('진행')),
    NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: tr('프로필')),
  ];

  final _pane = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    // 같은 const 탭 화면을 다시 쓰므로, 뜻풀이 묶음이 늦게 오면 KeyedSubtree 로 새로 그린다(th fc24dfa).
    final stack = ValueListenableBuilder<int>(
      valueListenable: UiLang.contentRev,
      builder: (_, rev, _) => KeyedSubtree(key: ValueKey('${UiLang.code}/$rev'), child: IndexedStack(index: _index, children: _screens)),
    );
    // 폰(한 화면): 하단 탭 + 내용 전체 화면
    if (!isWide(context)) {
      return Scaffold(
        body: stack,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: _tabs,
        ),
      );
    }
    // 넓은 화면(아이패드·태블릿·폴드 펼침): 레일 + 왼쪽 칸(탭 화면) | 오른쪽 칸(연 화면) — 일본어앱 main_screen 과 같은 구조(2026-11-02).
    // 회화 재생·카드 같은 학습은 openFull 로 전체 화면.
    final w = MediaQuery.sizeOf(context).width;
    final left = (w * 0.34).clamp(300.0, 440.0);
    return Pane(
      navKey: _pane,
      child: NavigatorPopHandler(
        onPopWithResult: (_) => _pane.currentState?.maybePop(),
        child: Scaffold(
          body: SafeArea(
            bottom: false,
            child: Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  labelType: w >= 900 ? NavigationRailLabelType.all : NavigationRailLabelType.selected,
                  backgroundColor: AppColors.washiDeep,
                  indicatorColor: AppColors.beni.withValues(alpha: 0.12),
                  selectedIconTheme: const IconThemeData(color: AppColors.beniDeep),
                  unselectedIconTheme: const IconThemeData(color: AppColors.muted),
                  selectedLabelTextStyle: const TextStyle(color: AppColors.beni, fontSize: 11, fontWeight: FontWeight.w600),
                  unselectedLabelTextStyle: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.w600),
                  destinations: [
                    for (final t in _tabs)
                      NavigationRailDestination(icon: t.icon, selectedIcon: t.selectedIcon, label: Text(t.label)),
                  ],
                  // 맨 아래 「앱 소개」 — 절벽구간 설명
                  trailing: Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: InkWell(
                          onTap: () => openPane(context, (_) => const AboutScreen()),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              const Icon(Icons.info_outline, color: AppColors.muted, size: 22),
                              const SizedBox(height: 4),
                              Text(tr('앱 소개'), style: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.w600)),
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const VerticalDivider(width: 1, thickness: 1, color: AppColors.line),
                SizedBox(width: left, child: stack),
                const VerticalDivider(width: 1, thickness: 1, color: AppColors.line),
                Expanded(
                  child: ClipRect(
                    child: Navigator(
                      key: _pane,
                      onGenerateInitialRoutes: (_, _) => [MaterialPageRoute(builder: (_) => const _PanePlaceholder())],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 오른쪽 칸이 비어 있을 때.
class _PanePlaceholder extends StatelessWidget {
  const _PanePlaceholder();

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.washi,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const TileBadge(text: 'TR', size: 56, color: AppColors.beni),
              const SizedBox(height: 14),
              Text(
                tr('왼쪽에서 고르면 여기에 열립니다 · 회화 재생·카드는 전체 화면'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cal,
      body: Stack(
        children: [
          const Positioned(top: 0, left: 0, right: 0, height: 260, child: MeshBackdrop()),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: const [
                              Text(
                                'Merhaba!',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.tinta,
                                  letterSpacing: -1,
                                ),
                              ),
                              SizedBox(width: 6),
                              Text('👋', style: TextStyle(fontSize: 22)),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            tr('오늘도 시작해요'),
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.tintaLight,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // 연속 학습 일수는 커리큘럼 기록에서(늘 1 이던 것). 0 이면 숨긴다
                    FutureBuilder<CurriculumState>(
                      future: Curriculum.load(),
                      builder: (_, s) {
                        final n = s.data?.streakShown(dayKey(DateTime.now())) ?? 0;
                        return n > 0 ? Padding(padding: const EdgeInsets.only(right: 8), child: StreakChip(days: n)) : const SizedBox.shrink();
                      },
                    ),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.cal,
                        border: Border.all(color: AppColors.gualda),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person, color: AppColors.rojo, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  tr('오늘의 학습'),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.rojo,
                    letterSpacing: -0.1,
                  ),
                ),
                const SizedBox(height: 8),
                const _TodayMission(),
                const SizedBox(height: 12),
                _MenuGrid(),
                const SizedBox(height: 28),
                const BandDivider(),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    tr('터키어유니버스 · 2026'),
                    style: TextStyle(
                      color: AppColors.tintaLight,
                      fontSize: 11,
                      letterSpacing: 4,
                    ),
                  ),
                ),
                const SizedBox(height: 120),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 홈 '오늘의 학습' — 첫 미완료 에피소드와 실제 진행도 연결.
class _TodayMission extends StatefulWidget {
  const _TodayMission();

  @override
  State<_TodayMission> createState() => _TodayMissionState();
}

class _TodayMissionState extends State<_TodayMission> {
  EpisodeMeta? _meta;
  int _learned = 0;
  int _total = 40;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await EpisodeCatalog.instance.ensureLoaded();
    final all = EpisodeCatalog.instance.all;
    if (all.isEmpty) return;
    final turns = await appDb.select(appDb.turns).get();
    final progress = await appDb.select(appDb.userProgress).get();
    final learnedIds = progress.where((p) => p.learned).map((p) => p.turnId).toSet();
    for (final meta in all) {
      final epTurns = turns
          .where((t) => t.level == meta.level && t.episodeId == meta.id)
          .toList();
      final total = epTurns.length;
      final learned = epTurns.where((t) => learnedIds.contains(t.id)).length;
      if (total == 0 || learned < total || meta == all.last) {
        if (mounted) {
          setState(() {
            _meta = meta;
            _learned = learned;
            _total = total == 0 ? 40 : total;
          });
        }
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final meta = _meta;
    if (meta == null) return const SizedBox(height: 120);
    final ratio = _total == 0 ? 0.0 : _learned / _total;
    return InkWell(
      onTap: () async {
        await openPane(context, (_) => EpisodeScreen(meta: meta));
        _load();
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.rojoDeep, AppColors.rojo],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              meta.level == 'L1' ? '${tr('초보')} 1' : meta.level, // 화면 언어로(uk 리뷰 12-10 ②) — 스페인어앱에서 옮겨 온 PRINCIPIANTE 가 남아 있었다
              style: const TextStyle(
                color: AppColors.gualdaBright,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${meta.level} · ${tr(meta.title)}',
              style: const TextStyle(
                color: AppColors.cal,
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              trf('메인 스토리 {0}', [meta.emoji]),
              style: TextStyle(color: AppColors.cal.withValues(alpha: 0.85), fontSize: 12),
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 6,
                backgroundColor: AppColors.rojoDeep,
                color: AppColors.gualda,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '$_learned / $_total',
              style: const TextStyle(color: AppColors.cal, fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

/// 메뉴 — 기초 → 문법 → 회화 → 단어 → 에피소드(일본어앱 순서, 기초 = 알파벳과 발음 2026-11-08).
class _MenuGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final sections = <(String, List<_MenuItem>)>[
      (tr('토크버스 커리큘럼'), [
        _MenuItem(label: tr('토크버스 커리큘럼'), sub: tr('레벨에서 다이얼로그를 골라 연습 · 80% 넘으면 다음 코스'), badge: 'TV', color: AppColors.rojoDeep, // 전 언어 공통(CURRICULUM_SPEC 2026-11-22)
          builder: (_) => const CurriculumScreen()),
        _MenuItem(label: tr('L0 자주 쓰는 문장'), sub: tr('하루 20문장 · 누적 복습'), badge: 'L0', color: AppColors.ai, // 2026-12-02 전 언어 공통(베트남어앱 과정이 본보기)
          builder: (_) => const L0CourseScreen()),
      ]),
      (tr('정규과정'), [
        _MenuItem(label: tr('언어감각 익히기'), sub: 'Dil duygusu', badge: 'L', color: AppColors.ai, // 일본어앱 정규과정(빌드 96~112, 2026-11-18 전달)
          builder: (_) => const SenseCourseScreen()),
      ]),
      (tr('기초'), [
        _MenuItem(label: tr('알파벳과 발음'), sub: tr('29자 · 모음조화'), badge: 'Çç', color: AppColors.beni,
          builder: (_) => const AlphabetScreen()),
      ]),
      (tr('문법'), [
        _MenuItem(label: tr('문법'), sub: 'Dilbilgisi', badge: 'G', color: AppColors.rojoDeep,
          builder: (_) => const GrammarHubScreen()),
        _MenuItem(label: tr('접사'), sub: 'Ekler', badge: '-ler', color: AppColors.ai,
          builder: (_) => const AffixDictionaryScreen()),
        // 「동사 활용」은 튀르키예어 자료(verbs_core.json)가 비어 있어 숨김 — 자료를 채우면 VerbScreen 을 다시 건다(2026-12-08).
      ]),
      (tr('회화'), [
        _MenuItem(label: tr('회화'), sub: 'Konuşma', badge: 'Ch', color: AppColors.rojo,
          builder: (_) => const DialogueHomeScreen()),
        if (kCustomScriptLive) // AI 회화 작성(일본어앱 공유 11-22) — 켜는 것은 사용자 결정
          _MenuItem(label: tr('AI 회화 작성'), sub: tr('상황을 적으면 맞춤 회화'), badge: 'AI', color: AppColors.beni,
            builder: (_) => const CustomScriptScreen()),
        _MenuItem(label: tr('문장 말하기'), sub: tr('한글 보고 튀르키예어로 · 10초/5초/2초'), badge: '🎙', color: AppColors.rojo,
          builder: (_) => const SpeakingPracticeScreen()),
        _MenuItem(label: tr('문장 카드'), sub: 'Cümleler', badge: 'S', color: AppColors.tinta,
          builder: (_) => const SentenceFlashcardScreen()),
        _MenuItem(label: tr('청크 검색'), sub: 'Arama', badge: '🔍', color: AppColors.gualdaDeep,
          builder: (_) => const ChunkSearchScreen()),
      ]),
      (tr('단어'), [
        _MenuItem(label: tr('절벽 단어'), sub: tr('L0~L4 · 빈도 2,308'), badge: 'F', color: AppColors.mar,
          builder: (_) => const WordFreqScreen()),
        _MenuItem(label: tr('단어'), sub: 'Kelime', badge: 'W', color: AppColors.oliva,
          builder: (_) => const TopicVocabScreen()),
        // 「표현」(주제별 표현)은 자료(travel_expressions.json)가 0묶음이라 메뉴에서 뺀다 — 채우면 되살림(외부 리뷰 12-13)
        _MenuItem(label: tr('단어 카드'), sub: 'Kartlar', badge: 'R', color: AppColors.gualdaDeep,
          builder: (_) => const WordFlashcardScreen()),
      ]),
      (tr('에피소드'), [
        _MenuItem(label: tr('에피소드'), sub: 'Bölümler', badge: 'Ep', color: AppColors.rojoDeep,
          builder: (_) => const ConversationScreen()),
      ]),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (title, items) in sections) ...[
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 8),
            child: Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.tinta, letterSpacing: -0.1)),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: 150, // 고정 높이 — 아이패드 왼쪽 좁은 칸(300~440)에서 비율로 잡으면 아래가 넘친다
            ),
            itemCount: items.length,
            itemBuilder: (context, i) => _MenuTile(item: items[i]),
          ),
        ],
      ],
    );
  }
}

class _MenuItem {
  final String label;
  final String sub;
  final String badge;
  final Color color;
  final WidgetBuilder builder;
  _MenuItem({
    required this.label,
    required this.sub,
    required this.badge,
    required this.color,
    required this.builder,
  });
}

class _MenuTile extends StatelessWidget {
  final _MenuItem item;
  const _MenuTile({required this.item});

  static const _labelStyle = TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.tinta);
  static final _spaced = RegExp(r'^[\u0000-\u024F\u0400-\u04FF]+$'); // 띄어 쓰는 글자(라틴·키릴)

  /// 칸보다 긴 낱말(Alphabet & pronunciation, Talkverse-Lehrplan)이 낱말 중간에서 끊기지 않게,
  /// 두 줄로 나눈 뒤 통째로 줄여 넣는다(NOTICES 12-10 00:40). 띄어 쓰지 않는 글자는 그대로 두 줄.
  static Widget _label(String raw) {
    final label = UiLang.tr(raw);
    final words = label.split(' ');
    final long = words.fold<int>(0, (m, w) => w.length > m ? w.length : m);
    if (long < 11 || !_spaced.hasMatch(label)) {
      return Text(raw, style: _labelStyle, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis);
    }
    var best = 1, diff = 1 << 30;
    for (var i = 1; i < words.length; i++) {
      final d = (words.sublist(0, i).join(' ').length - words.sublist(i).join(' ').length).abs();
      if (d < diff) {
        diff = d;
        best = i;
      }
    }
    final two = words.length < 2 ? label : '${words.sublist(0, best).join(' ')}\n${words.sublist(best).join(' ')}';
    return FittedBox(fit: BoxFit.scaleDown, child: m.Text(two, style: _labelStyle, textAlign: TextAlign.center));
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => openPane(context, item.builder),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cal,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.gualda),
          boxShadow: const [
            BoxShadow(color: Color(0x1A32325D), blurRadius: 5, offset: Offset(0, 2), spreadRadius: -1),
            BoxShadow(color: Color(0x14000000), blurRadius: 3, offset: Offset(0, 1), spreadRadius: -1),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TileBadge(text: item.badge, size: 44, color: item.color),
              const SizedBox(height: 8),
              // 다른 화면 언어에서 이름이 두 줄이 되면 칸(고정 150)을 넘쳤다(영어 화면 11px) — 둘 다 Flexible 로 줄여 넣는다
              Flexible(child: _label(item.label)),
              const SizedBox(height: 2),
              Flexible(
                child: Text(
                  item.sub,
                  style: const TextStyle(fontSize: 10, color: AppColors.tintaLight),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
