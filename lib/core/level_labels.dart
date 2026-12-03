// 화면 표기 이름 모음.
// 화면 표기(~/talkverse/VI_STANDARD.md §1·§2). 내부 키(R1·L1)·편 id(r1_…)·경로·열람 기록 id 는 그대로 둔다.

/// 절벽 구간 키 R1~R5 → 화면 이름. L0 는 하나(사용자 12-03) — 저장 키 R1·R2(옛 L0A·L0B)는 그대로 두고 둘 다 L0 로 보인다.
const kCliffNames = ['L0', 'L1', 'L2', 'L3'];
String cliffLabel(String key) {
  final m = RegExp(r'^R([1-5])$').firstMatch(key);
  if (m == null) return key;
  final n = int.parse(m.group(1)!);
  return kCliffNames[n <= 2 ? 0 : n - 2];
}

/// 회화 단계 키 R0~R4 → 화면 L1~L4. L0 에는 회화가 없으므로 R0·R1 은 커리큘럼 1단계와 같이 L1 로 보인다.
String levelLabel(String key) {
  final m = RegExp(r'^R([0-4])$').firstMatch(key);
  if (m == null) return key;
  final n = int.parse(m.group(1)!);
  return 'L${n < 1 ? 1 : n}';
}

/// 언어감각 급 id L1~L10 → 화면 S1~S10(S = 세션).
String senseLabel(String id) {
  final m = RegExp(r'^L(\d+)$').firstMatch(id);
  return m == null ? id : 'S${m.group(1)}';
}
