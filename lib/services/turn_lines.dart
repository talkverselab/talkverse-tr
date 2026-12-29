import '../data/db/app_database.dart';
import '../screens/episode_screen.dart' show EpisodeCatalog;
import 'dialogue_audio.dart';
import 'dialogue_service.dart';
import 'learner_prefs.dart';
import 'tts_service.dart';

/// DB `turns` 한 줄 듣기(문장 카드·문장 말하기·청크 검색) — 회화 화면처럼 서버 녹음 먼저, 없으면 기기 음성(2026-12-29).
/// 옛 이야기(L1)의 회화 편 id 는 `L1_<편>`, 새 회화(R0~R4)는 편 id 그대로다.
Dialogue? dialogueOfRow(TurnRow t) {
  final id = t.episodeId;
  return id == null ? null : DialogueService.instance.byId(id) ?? DialogueService.instance.byId('${t.level}_$id');
}

/// 화면에 보일 글 — 표에는 `{name}` 같은 자리가 그대로 들어 있어, 회화 화면과 같은 방식으로 채운다(2026-12-29).
extension TurnShown on TurnRow {
  String get tlShown => LearnerPrefs.fill(es);
  String get rdShown => LearnerPrefs.fill(rd ?? '', 'rd');
  String get koShown => LearnerPrefs.fill(ko ?? '', 'ko');
  String get noteShown => LearnerPrefs.fill(note ?? '', 'ko');
}

Future<void> speakRow(TurnRow t) async {
  final d = dialogueOfRow(t);
  final now = d?.turns.where((x) => x.num == t.num).firstOrNull;
  if (d != null && now != null) return speakTurn(d, now);
  await TtsService.instance.speakAs(t.tlShown, gender: EpisodeCatalog.instance.speaker(t.level, t.speaker).gender);
}

Future<void> stopRow() => DialogueAudio.instance.stop();
