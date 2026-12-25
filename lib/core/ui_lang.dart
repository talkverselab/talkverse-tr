import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

import '../services/script_sync.dart';
import 'l10n_dict.dart';
import 'prefs.dart';

/// 화면 언어(설명 언어) — 출시 43개국에서 쓰는 말 가운데 고른다(사용자 지시 2026-12-03).
/// 처음 로그인할 때 고르고 프로필에서 바꾼다. 원문은 한국어이고, 번역 묶음 `i18n/<코드>.json` 이
/// 「한국어 문장 → 그 언어 문장」 표다. 묶음은 서버 원고(ScriptSync)로도 받아 빌드 없이 고칠 수 있다.
/// 묶음에 없는 문장은 앱 안 옛 사전(영·일·중 간체)에서 찾고, 거기도 없으면 한국어 그대로 나온다.
/// 베트남어앱 `ui_lang.dart`(d0b2495)를 옮김 — 터키어앱은 가르치는 말(tr)이 목록에 없어 뺄 것이 없고 vi 를 더한다.
class UiLang {
  UiLang._();

  /// (코드, 그 언어로 쓴 이름, 한국어 이름)
  static const langs = <(String, String, String)>[
    ('ko', '한국어', '한국어'),
    ('en', 'English', '영어'),
    ('ja', '日本語', '일본어'),
    ('zh-Hant', '繁體中文', '중국어 번체'),
    ('th', 'ไทย', '태국어'),
    ('id', 'Bahasa Indonesia', '인도네시아어'),
    ('ms', 'Bahasa Melayu', '말레이어'),
    ('fil', 'Filipino', '필리핀어'),
    ('my', 'မြန်မာ', '미얀마어'),
    ('km', 'ខ្មែរ', '크메르어'),
    ('lo', 'ລາວ', '라오어'),
    ('hi', 'हिन्दी', '힌디어'),
    ('uz', 'Oʻzbekcha', '우즈베크어'),
    ('kk', 'Қазақша', '카자흐어'),
    ('mn', 'Монгол', '몽골어'),
    ('es', 'Español', '스페인어'),
    ('pt', 'Português', '포르투갈어'),
    ('de', 'Deutsch', '독일어'),
    ('fr', 'Français', '프랑스어'),
    ('it', 'Italiano', '이탈리아어'),
    ('nl', 'Nederlands', '네덜란드어'),
    ('vi', 'Tiếng Việt', '베트남어'),
    ('zh', '简体中文', '중국어 간체'), // 옛 빌드에서 고른 사람이 있어 남긴다(묶음 없이 앱 안 사전)
  ];

  static String code = 'ko';
  static bool chosen = false;

  /// 바뀌면 앱 전체를 다시 그린다(main.dart 가 듣는다).
  static final ValueNotifier<String> notifier = ValueNotifier<String>('ko');

  static const _key = 'app_lang'; // 옛 표시 언어 설정(ko·en·ja·zh)을 그대로 잇는다
  static Map<String, String> _dict = const {};
  static Map<String, String> _s = const {};
  static List<(RegExp, String)> _t = const [];
  static final Map<String, String> _memo = {};
  static final _hangul = RegExp('[가-힣]');
  static final _mark = RegExp(r'^([^\p{L}\p{N}\s]+\s+)(\S[\s\S]*)$', unicode: true);
  static final _lead = RegExp(r'^([^\p{L}\p{N}]+)(\p{L}[\s\S]*)$', unicode: true);
  static Map<String, String> _c = const {};
  static final _firstGap = RegExp(r'^(\S+\s+)(\S[\s\S]*)$'); // 화면 문구와 한국어가 겹치는 낱말 뜻(「나」= Me / I, 「목」= Thu / neck)

  static String nameOf(String c) =>
      langs.firstWhere((l) => l.$1 == c, orElse: () => langs.first).$2;

  static Future<void> init() async {
    final p = await Prefs.getInstance();
    final c = p.getString(_key);
    chosen = c != null;
    // 아직 안 골랐으면 기기 언어로 짐작해 둔다 — 첫 실행의 내려받기 화면이 언어 고르기보다 먼저 나온다(uk 12-25, vi 4e54f2a4).
    // chosen 은 false 그대로라 고르기 화면은 나온다.
    final use = c ?? guess();
    if (langs.any((l) => l.$1 == use)) {
      code = use;
      await _load();
    }
    notifier.value = code;
  }

  /// 기기 언어에서 짐작한 첫 제안.
  static String guess([Locale? device]) {
    final l = device ?? PlatformDispatcher.instance.locale;
    if (l.languageCode == 'zh') return 'zh-Hant';
    if (l.languageCode == 'tl') return 'fil';
    return langs.any((x) => x.$1 == l.languageCode) ? l.languageCode : 'en';
  }

  static Future<void> set(String c) async {
    code = c;
    chosen = true;
    final p = await Prefs.getInstance();
    await p.setString(_key, c);
    await _load();
    notifier.value = c;
  }

  static Future<void> _load() => _load0();

  /// 새 서버 원고를 받은 뒤 번역 묶음을 다시 읽는다.
  static Future<void> reload() => _load0(fetch: false);

  static int _seq = 0;

  /// 다 읽은 다음 한꺼번에 바꾼다 — 읽는 동안 비워 두면 화면이 잠깐 한국어로 비친다(uk 12-25 ④, mn 1cafd88).
  /// 그사이 언어가 바뀌었거나 더 나중에 시작한 읽기가 있으면 읽은 것을 버린다.
  static Future<void> _load0({bool fetch = true}) async {
    final seq = ++_seq;
    final code = UiLang.code;
    final dict = switch (code) {
      'en' => kDictEn,
      'ja' => kDictJa,
      'zh' => kDictZh,
      _ => const <String, String>{},
    };
    if (code == 'ko') {
      _memo.clear();
      _c = const {};
      _s = const {};
      _t = const [];
      _dict = dict;
      return;
    }
    final s = <String, String>{};
    final t = <(RegExp, String)>[];
    // 화면 문구 묶음(앱 안 + 서버 원고) → 학습 자료 뜻풀이 묶음(기기에 받아 둔 것, 고른 언어 것만)
    final texts = <String>[];
    try {
      texts.add(await ScriptSync.instance.load('i18n/$code.json'));
    } catch (_) {}
    // 뜻풀이는 영어 묶음을 밑에 깔고 고른 언어 것을 덮는다 — 아직 그 언어 뜻풀이가 없으면 영어로 보인다.
    final content = <String, String>{};
    final cw = <String, String>{};
    for (final c in {'en', code}) {
      try {
        final f = await _contentFile(c);
        if (!f.existsSync()) continue;
        final j = json.decode(await f.readAsString()) as Map<String, dynamic>;
        (j['s'] as Map<String, dynamic>? ?? const {}).forEach((k, v) {
          if (v is String && v.isNotEmpty) content[k] = v;
        });
        (j['c'] as Map<String, dynamic>? ?? const {}).forEach((k, v) {
          if (v is String && v.isNotEmpty) cw[k] = v;
        });
      } catch (_) {}
    }
    s.addAll(content);
    for (final text in texts) {
      try {
        final j = json.decode(text) as Map<String, dynamic>;
        (j['s'] as Map<String, dynamic>? ?? const {}).forEach((k, v) {
          if (v is String && v.isNotEmpty) s[k] = v;
        });
        for (final e in (j['t'] as List? ?? const [])) {
          final ko = e[0] as String, tr = e[1] as String;
          if (tr.isEmpty) continue;
          // 「{0}편 남음」 → ^(.+?)편 남음$
          final parts = ko.split(RegExp(r'\{\d+\}'));
          final order = RegExp(
            r'\{(\d+)\}',
          ).allMatches(ko).map((m) => m[1]!).toList();
          final re = RegExp(
            '^${parts.map(RegExp.escape).join('(.+?)')}\$',
            dotAll: true,
          );
          var out = tr;
          for (var i = 0; i < order.length; i++) {
            out = out.replaceAll('{${order[i]}}', '\u0001$i\u0002');
          }
          t.add((re, out));
        }
      } catch (_) {
        /* 묶음이 없으면 한국어 그대로 */
      }
    }
    if (seq != _seq) return;
    _memo.clear();
    _dict = dict;
    _c = cw;
    _s = s;
    _t = t;
    if (fetch) {
      _fetchContent(code).ignore();
      if (code != 'en') _fetchContent('en').ignore();
    } else {
      contentRev.value++;
    }
  }

  /// 뜻풀이 묶음을 새로 받아 바꿔 끼울 때마다 1씩 오른다 — 이미 그려진 탭 화면이 듣고 다시 그린다
  /// (묶음이 늦게 도착하면 홈 카드가 한국어로 남는 문제, th fc24dfa · NOTICES 12-09 10:30).
  static final ValueNotifier<int> contentRev = ValueNotifier<int>(0);

  /// 학습 자료 뜻풀이 묶음 — 언어마다 크므로(수만 문장) 고른 언어 것만, 서버 자리
  /// `script/<앱>/i18n_content/<코드>.json` 에서 받는다. 서버 파일이 바뀌면(ETag) 다시 받아 다음 화면부터 쓴다.
  static Future<File> _contentFile(String c) async => File(
    '${(await getApplicationSupportDirectory()).path}/tr_i18n_content_$c.json',
  );

  static Future<void> _fetchContent(String c) async {
    try {
      final p = await Prefs.getInstance();
      final tagKey = 'i18n_content_etag_$c';
      final f = await _contentFile(c);
      final r = await http
          .get(
            Uri.parse(
              'https://auth.talkverse.uk/art/script/tr/i18n_content/$c.json',
            ),
            headers: {
              if (f.existsSync() && p.getString(tagKey) != null)
                'If-None-Match': p.getString(tagKey)!,
            },
          )
          .timeout(const Duration(seconds: 40));
      if (r.statusCode != 200) return;
      json.decode(utf8.decode(r.bodyBytes)); // 깨진 것은 쓰지 않는다
      await f.writeAsBytes(r.bodyBytes, flush: true);
      final tag = r.headers['etag'];
      if (tag != null) await p.setString(tagKey, tag);
      if (c == code || c == 'en') await _load0(fetch: false);
    } catch (_) {
      /* 없거나 끊기면 다음에 */
    }
  }

  /// 낱말 뜻(학습 자료)을 고른 화면 언어로 — 같은 한국어가 화면 문구에도 있으면 학습 자료 쪽 번역을 쓴다.
  /// [word](배우는 말)를 주면 「낱말|뜻」 열쇠를 먼저 본다 — 한국어 뜻이 같은 다른 낱말(다리 = bacak·köprü)을 가른다.
  static String trWord(String ko, [String? word]) =>
      code == 'ko' ? ko : ((word == null ? null : _c['$word|$ko']) ?? _c[ko] ?? tr(ko));

  /// 한국어 문장을 고른 화면 언어로. 표에 없으면 그대로.
  static String tr(String ko) {
    if (code == 'ko' || ko.isEmpty || !_hangul.hasMatch(ko)) return ko;
    final hit = _s[ko] ?? _dict[ko];
    if (hit != null) return hit;
    final m = _memo[ko];
    if (m != null) return m;
    var out = ko;
    final trimmed = ko.trim();
    final h2 = trimmed.length != ko.length
        ? (_s[trimmed] ?? _dict[trimmed])
        : null;
    // 「💡 메모」는 틀(「{0}회」 등)보다 먼저 표시만 떼고 표에서 찾는다 — 「💡 bir şans = 기회」가 틀에 걸리지 않게(uk 12-26)
    final mark = _mark.firstMatch(trimmed);
    final h3 = mark == null ? null : (_s[mark[2]] ?? _dict[mark[2]]);
    if (h2 != null) {
      out = ko.replaceFirst(trimmed, h2);
    } else if (h3 != null) {
      out = ko.replaceFirst(trimmed, '${mark![1]}$h3');
    } else {
      for (final (re, tpl) in _t) {
        final mm = re.firstMatch(ko);
        if (mm == null) continue;
        out = tpl.replaceAllMapped(
          RegExp('\u0001(\\d+)\u0002'),
          (x) => tr(mm.group(int.parse(x[1]!) + 1) ?? ''),
        );
        break;
      }
      // 「💡 kelime = 낱말」「☕ 수업 끝나고」처럼 앞에 그림 글자·기호가 붙은 내용 — 앞을 떼고 뒤만 옮긴다
      if (identical(out, ko)) {
        final pm = _lead.firstMatch(trimmed);
        if (pm != null) {
          final rest = tr(pm[2]!);
          if (rest != pm[2]) out = ko.replaceFirst(trimmed, '${pm[1]}$rest');
        }
      }
      // 「💡 -mış = …」처럼 뒤가 기호(-)로 시작하는 메모는 위에서 「-」까지 떼여 못 찾는다 — 첫 빈칸에서 잘라 다시(NOTICES 12-09 06:20 ②)
      if (identical(out, ko)) {
        final sm = _firstGap.firstMatch(trimmed);
        if (sm != null && !RegExp(r'^\p{L}', unicode: true).hasMatch(trimmed)) {
          final rest = tr(sm[2]!);
          if (rest != sm[2]) out = ko.replaceFirst(trimmed, '${sm[1]}$rest');
        }
      }
    }
    if (_memo.length > 4000) _memo.clear();
    return _memo[ko] = out;
  }
}
