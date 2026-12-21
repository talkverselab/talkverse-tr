import 'dart:convert';
import 'dart:io';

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
/// + 사용자 12-13 추가 7개(간체 중국어·러시아어·폴란드어·헝가리어·그리스어·아랍어·페르시아어 — 한국어앱의 8개에서
/// 가르치는 말 튀르키예어만 뺌) = 29개. 옛 「简体中文」(zh, 앱 안 사전만)은 간체 zh-Hans 로 바뀌었다(앱 안 사전은 그 밑에 깐다).
/// 아랍어·페르시아어는 화면 전체를 오른쪽에서 왼쪽으로([rtl]).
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
    ('zh-Hans', '简体中文', '중국어 간체'), // 옛 「zh」(앱 안 사전만) 자리 — 저장 값 zh 는 init 에서 zh-Hans 로 바꾼다(12-13)
    ('ru', 'Русский', '러시아어'),
    ('pl', 'Polski', '폴란드어'),
    ('hu', 'Magyar', '헝가리어'),
    ('el', 'Ελληνικά', '그리스어'),
    ('ar', 'العربية', '아랍어'),
    ('fa', 'فارسی', '페르시아어'),
  ];

  /// 오른쪽에서 왼쪽으로 쓰는 말(아랍어·페르시아어) — 앱 틀(embed.dart MaterialApp.builder)이 화면 전체를 RTL 로 그린다(12-13).
  static bool isRtl(String c) => c == 'ar' || c == 'fa';
  static bool get rtl => isRtl(code);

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
  static final _lead = RegExp(r'^([^\p{L}\p{N}]+)(\p{L}[\s\S]*)$', unicode: true);
  static Map<String, String> _c = const {};
  static final _firstGap = RegExp(r'^(\S+\s+)(\S[\s\S]*)$'); // 화면 문구와 한국어가 겹치는 낱말 뜻(「나」= Me / I, 「목」= Thu / neck)

  static String nameOf(String c) =>
      langs.firstWhere((l) => l.$1 == c, orElse: () => langs.first).$2;

  static Future<void> init() async {
    final p = await Prefs.getInstance();
    var c = p.getString(_key);
    if (c == 'zh') {
      c = 'zh-Hans'; // 옛 「简体中文」(앱 안 사전) → 간체 묶음(12-13)
      await p.setString(_key, c);
    }
    chosen = c != null;
    if (c != null && langs.any((l) => l.$1 == c)) {
      code = c;
      await _load();
    }
    notifier.value = code;
  }

  /// 기기 언어에서 짐작한 첫 제안.
  static String guess() {
    final l = PlatformDispatcher.instance.locale;
    // 중국어: 간체(글자 표시 Hans, 또는 표시가 없고 본토·싱가포르·말레이시아) / 그 밖은 번체(대만·홍콩·마카오)
    if (l.languageCode == 'zh') {
      return (l.scriptCode == 'Hans' || (l.scriptCode == null && const {'CN', 'SG', 'MY'}.contains(l.countryCode))) ? 'zh-Hans' : 'zh-Hant';
    }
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

  static Future<void> _load0({bool fetch = true}) async {
    _memo.clear();
    _c = const {};
    _s = const {};
    _t = const [];
    _dict = switch (code) {
      'en' => kDictEn,
      'ja' => kDictJa,
      'zh-Hans' => kDictZh, // 앱 안 옛 사전(간체) — 간체 묶음에 없는 문장만
      _ => const {},
    };
    if (code == 'ko') return;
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
    _c = cw;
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
    if (h2 != null) {
      out = ko.replaceFirst(trimmed, h2);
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

/// 「A → B」 사이 화살표 — 오른쪽에서 왼쪽으로 쓰는 화면(아랍어·페르시아어)에서는 차례가 거꾸로 그려지므로 ←(12-13).
/// (지금 코드에 직접 쓴 화살표는 터키어 낱말 사이뿐이라 그대로 → — 라틴 글자 사이라 RTL 화면에서도 왼쪽에서 오른쪽으로 읽힌다)
String get arrowFwd => UiLang.rtl ? '←' : '→';
