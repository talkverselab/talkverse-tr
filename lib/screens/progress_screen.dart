import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart' hide Text;
import '../core/tr_text.dart';

import '../core/theme.dart';
import '../services/memorized_store.dart';
import '../embed.dart';
import '../widgets/spanish_decor.dart';
import '../core/l10n.dart';

/// 진행 — 턴 학습 / 동사 / 단어 집계.
class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  int _turnsTotal = 0;
  int _turnsLearned = 0;
  int _verbsTotal = 0;
  int _verbsKnown = 0;
  int _wordsTotal = 0;
  int _wordsKnown = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final turnsTotal = await appDb.turns.count().getSingle();
    final progress = await appDb.select(appDb.userProgress).get();
    final verbsTotal = await appDb.verbs.count().getSingle();
    final vp = await appDb.select(appDb.verbProgress).get();
    final words = await (appDb.select(appDb.words)..where((w) => w.region.equals('conv').not())).get();
    final wordsTotal = words.length;
    // 익힌 수 = 「외웠어요」 기록(MemorizedStore) — 예전에는 전체 수를 그대로 넣어 새 앱에서도 100% 로 보였다(uk 리뷰 12-10 ①)
    await MemorizedStore.load();
    final wordsKnown = words.where((w) => MemorizedStore.contains(w.word)).length;
    if (!mounted) return;
    setState(() {
      _turnsTotal = turnsTotal;
      _turnsLearned = progress.where((p) => p.learned).length;
      _verbsTotal = verbsTotal;
      _verbsKnown = vp.where((p) => p.known).length;
      _wordsTotal = wordsTotal;
      _wordsKnown = wordsKnown;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cal,
      appBar: AppBar(
        title: Text(tr('진행')),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _StatCard(
                  label: tr('회화 턴'),
                  badge: 'Ch',
                  done: _turnsLearned,
                  total: _turnsTotal,
                  color: AppColors.rojo,
                ),
                const SizedBox(height: 10),
                if (_verbsTotal > 0) _StatCard(
                  label: tr('핵심 동사'),
                  badge: 'V',
                  done: _verbsKnown,
                  total: _verbsTotal,
                  color: AppColors.irregular,
                ),
                if (_verbsTotal > 0) const SizedBox(height: 10),
                _StatCard(
                  label: tr('절벽 단어'),
                  badge: 'W',
                  done: _wordsKnown,
                  total: _wordsTotal,
                  color: AppColors.oliva,
                ),
                const SizedBox(height: 24),
                const BandDivider(),
                const SizedBox(height: 12),
                Center(
                  child: Text(
                    'Damlaya damlaya göl olur', // 터키어 속담(방울방울 모여 호수가 된다) — 스페인어앱 문구가 남아 있었다
                    style: TextStyle(color: AppColors.tintaLight, fontSize: 12, letterSpacing: 2),
                  ),
                ),
              ],
            ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String badge;
  final int done;
  final int total;
  final Color color;
  const _StatCard({
    required this.label,
    required this.badge,
    required this.done,
    required this.total,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : done / total;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            TileBadge(text: badge, size: 44, color: color),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 7,
                      backgroundColor: AppColors.calDeep,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$done / $total  (${(ratio * 100).toStringAsFixed(0)}%)',
                    style: const TextStyle(fontSize: 11, color: AppColors.tintaLight),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
