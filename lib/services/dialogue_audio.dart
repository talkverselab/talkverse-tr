import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show debugPrint;

import '../core/prefs.dart';
import 'dialogue_service.dart';
import 'learner_prefs.dart';
import 'tts_service.dart';

/// 회화 턴의 생성 음성(mp4) — 베트남어앱 `dialogue_audio.dart` 를 터키어판으로(2026-12-03, 전 언어 공통 「회화 음성은 서버 목록에서」).
/// 목록 `GET https://auth.talkverse.uk/art/tr/audio/manifest` → items[{episode, turn, voice(m|f = 학습자 성별 판), key, ms, text}].
/// 음성을 서버에 다시 올리면 목록의 key(?v=지문)가 바뀌어 새 빌드 없이 새 소리가 나온다.
/// 녹음 문장이 지금 대사와 다르거나(원고를 고친 뒤 음성을 아직 안 올림) 음성이 없으면 기기 음성([TtsService])으로 읽는다.
class DialogueAudio {
  DialogueAudio._();
  static final DialogueAudio instance = DialogueAudio._();

  static const manifestUrl = 'https://auth.talkverse.uk/art/tr/audio/manifest';
  static const _kBody = 'dlg_audio_manifest_tr';
  static const _kAt = 'dlg_audio_manifest_tr_at';
  static const _ttl = Duration(hours: 6);

  /// 시험용 — 목록 요청을 바꿔 끼운다.
  static Future<String?> Function(String url)? fetchForTest;

  String _base = 'https://auth.talkverse.uk/art/';
  Map<String, Map<int, Map<String, ({String key, int ms, String text})>>> _idx = {}; // 편 → 턴 → 판(m|f) → 음성
  Future<void>? _loading;
  AudioPlayer? _player;
  Completer<void>? _wait;
  int _gen = 0;

  int get count => _idx.values.fold(0, (a, e) => a + e.length);

  /// 목록을 읽는다(기기에 둔 것 먼저, 오래됐으면 서버에서 다시). 여러 번 불러도 한 번만 돈다.
  Future<void> load() => _loading ??= _load();

  Future<void> _load() async {
    final prefs = await Prefs.getInstance();
    final cached = prefs.getString(_kBody);
    final fresh = DateTime.now().millisecondsSinceEpoch - (prefs.getInt(_kAt) ?? 0) < _ttl.inMilliseconds;
    if (cached != null) apply(cached);
    if (cached != null && fresh && _idx.isNotEmpty) return;
    try {
      final body = await (fetchForTest ?? _get)(manifestUrl);
      if (body != null && apply(body)) {
        await prefs.setString(_kBody, body);
        await prefs.setInt(_kAt, DateTime.now().millisecondsSinceEpoch);
      }
    } catch (e) {
      debugPrint('DialogueAudio: 목록 실패 $e');
    }
  }

  static Future<String?> _get(String url) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
    try {
      final res = await (await client.getUrl(Uri.parse(url))).close().timeout(const Duration(seconds: 12));
      return res.statusCode == 200 ? await res.transform(utf8.decoder).join() : null;
    } finally {
      client.close();
    }
  }

  /// 목록 본문을 읽어 들인다. 쓸 수 있으면 true.
  bool apply(String body) {
    try {
      final j = json.decode(body) as Map;
      final idx = <String, Map<int, Map<String, ({String key, int ms, String text})>>>{};
      for (final m in (j['items'] as List).cast<Map>()) {
        final ep = '${m['episode'] ?? ''}', key = '${m['key'] ?? ''}', voice = '${m['voice'] ?? ''}';
        final turn = (m['turn'] as num?)?.toInt();
        if (ep.isEmpty || key.isEmpty || turn == null) continue;
        idx.putIfAbsent(ep, () => {}).putIfAbsent(turn, () => {})[voice] = (key: key, ms: (m['ms'] as num?)?.toInt() ?? 0, text: '${m['text'] ?? ''}');
      }
      if (idx.isEmpty) return false;
      final b = '${j['base'] ?? ''}';
      if (b.startsWith('http')) _base = b.endsWith('/') ? b : '$b/';
      _idx = idx;
      _full.clear();
      return true;
    } catch (e) {
      debugPrint('DialogueAudio: 목록 파싱 실패 $e');
      return false;
    }
  }

  /// 녹음 문장과 지금 대사가 같은지 — 대소문자·구두점·공백·모자(hikaye = hikâye)는 무시, 대사의 `{…}` 자리(이름·나라)는 녹음의 어떤 말과도 맞는다.
  static bool sameText(String rec, String script) {
    String n(String s) => s.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase().replaceAll('â', 'a').replaceAll('î', 'i').replaceAll('û', 'u').replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '');
    final parts = script.replaceAll(RegExp(r'[（(][^)）]*[)）]'), '').split(RegExp(r'\{[a-z_]+\}')).map(n).toList();
    final r = n(rec);
    if (parts.length == 1) return r == parts[0];
    if (!r.startsWith(parts.first) || !r.endsWith(parts.last)) return false;
    var at = parts.first.length;
    for (final p in parts.sublist(1, parts.length - 1)) {
      final i = r.indexOf(p, at);
      if (i < 0) return false;
      at = i + p.length;
    }
    return at <= r.length - parts.last.length;
  }

  /// 이 턴에 쓸 음성(지금 학습자 성별 판, 없으면 다른 판) — 녹음 문장이 대사와 다르면 null.
  ({String key, int ms, String text})? line(String episode, DialogueTurn t) => lineAt(episode, t.num, t.tl);

  /// 묶음 [episode] 의 [num] 번째 줄 녹음 — 회화 턴 말고도 L0 문장(묶음 `l0`, 번호 = 문장 번호)이 같은 목록에 실린다.
  ({String key, int ms, String text})? lineAt(String episode, int num, String text) {
    final v = _idx[episode]?[num];
    if (v == null) return null;
    final l = v[LearnerPrefs.isFemale ? 'f' : 'm'] ?? v['m'] ?? v['f'];
    return l != null && sameText(l.text, text) ? l : null;
  }

  final Map<String, bool> _full = {};

  /// 편의 모든 줄에 녹음이 있는지(지금 학습자 성별 판 기준). 한 줄이라도 빠지면 그 편은 전부 기기 음성으로 읽는다 —
  /// 한 편 안에서 녹음 목소리와 기기 음성이 섞이지 않게(uk 판정 12-08).
  bool fullyRecorded(Dialogue d) => _full.putIfAbsent('${d.id}/${LearnerPrefs.isFemale}', () => d.turns.every((t) => line(d.id, t) != null));

  /// 음성을 끝까지 재생한다. 음성이 없거나 재생에 실패하면 false(부르는 쪽이 기기 음성으로 넘긴다).
  Future<bool> play(String episode, DialogueTurn t, {double rate = 1.0}) => playAt(episode, t.num, t.tl, rate: rate);

  Future<bool> playAt(String episode, int num, String text, {double rate = 1.0}) async {
    final l = lineAt(episode, num, text);
    if (l == null) return false;
    final my = ++_gen;
    try {
      await TtsService.instance.stop();
      final p = _player ??= AudioPlayer();
      await p.stop();
      final old = _wait;
      if (old != null && !old.isCompleted) old.complete();
      final done = _wait = Completer<void>();
      final sub = p.onPlayerComplete.listen((_) {
        if (!done.isCompleted) done.complete();
      });
      try {
        await p.setPlaybackRate(rate);
        await p.play(UrlSource('$_base${l.key}')).timeout(const Duration(seconds: 12));
        if (my != _gen) return true;
        await p.setPlaybackRate(rate); // 일부 기기는 재생을 시작한 뒤에야 속도가 먹는다
        await done.future.timeout(Duration(milliseconds: (l.ms / rate).round() + 6000), onTimeout: () {});
      } finally {
        await sub.cancel();
      }
      return true;
    } catch (e) {
      debugPrint('DialogueAudio: 재생 실패 $episode/$num $e');
      return false;
    }
  }

  Future<void> stop() async {
    _gen++;
    final w = _wait;
    if (w != null && !w.isCompleted) w.complete();
    try {
      await _player?.stop();
    } catch (_) {}
    await TtsService.instance.stop();
  }
}

/// 대사 한 줄 읽기: 서버에 그 턴의 녹음이 있고 문장이 같으면 그것, 아니면 기기 음성. [ttsRate] 는 기기 음성 속도(0.45 = 보통).
Future<void> speakTurn(Dialogue d, DialogueTurn t, {double? ttsRate}) async {
  final rate = ((ttsRate ?? 0.45) / 0.45).clamp(0.5, 2.0).toDouble();
  final a = DialogueAudio.instance;
  if (a.fullyRecorded(d) && await a.play(d.id, t, rate: rate)) return;
  await TtsService.instance.speakAs(LearnerPrefs.fill(t.tl).replaceAll(RegExp(r'[（(][^)）]*[)）]'), ''), gender: d.voiceGender(t.speaker), rate: ttsRate);
}

/// L0 「자주 쓰는 문장」 한 줄 읽기: 서버 녹음(묶음 `l0`, 번호 = 문장 id `s012` 의 12)이 있고 문장이 같으면 그것, 아니면 기기 음성.
Future<void> speakL0(String id, String tl) async {
  final n = int.tryParse(id.replaceAll(RegExp(r'\D'), '')) ?? 0;
  if (n > 0 && await DialogueAudio.instance.playAt('l0', n, tl)) return;
  await TtsService.instance.speak(tl);
}
