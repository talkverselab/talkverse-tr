import 'ui_lang.dart';

export 'ui_lang.dart';

/// UI 문구 — 고른 화면 언어([UiLang])로. 번역 묶음 → 앱 안 옛 사전 → 한국어 그대로.
String tr(String ko) => UiLang.tr(ko);

/// 보간 문구 — 템플릿의 `{0}`, `{1}`… 자리에 값을 채운다.
/// 예) trf('{0}단계 · 문장당 {1}초', [stage, sec])
String trf(String template, List<Object?> args) {
  var s = UiLang.tr(template);
  for (var i = 0; i < args.length; i++) {
    s = s.replaceAll('{$i}', '${args[i]}');
  }
  // 영어 화면 「1 episodes」 → 「1 episode」(uk 12-10 영어 네 곳 확인 — 단수)
  if (UiLang.code == 'en') {
    s = s.replaceAllMapped(_enOne, (m) => '${m[1]}1 ${m[2]}');
  }
  return s;
}

final _enOne = RegExp(r'(^|[^\d.,/])1 (episode|sentence|item|time|word|day|point|pattern|example|lesson|card|expression|stage|minute|more episode)s\b');
