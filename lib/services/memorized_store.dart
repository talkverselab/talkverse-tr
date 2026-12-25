import 'package:flutter/foundation.dart';
import '../core/prefs.dart';

/// 외우기 모드: 전체 보기 / 터키어·독음 가림 / 뜻 가림.
enum StudyMode { all, hideTx, hideKo }

/// 외운 단어·문장 저장소 (원문 키, SharedPreferences 영구 저장).
class MemorizedStore {
  MemorizedStore._();
  static const _key = 'memorized_words';
  /// 표기를 고친 낱말(옛 글자 → 새 글자) — 글자가 열쇠라, 고치면 외운 표시가 떨어지지 않게 여기에 적는다.
  static const _renamed = {
    'hoşçakal': 'hoşça kal',
    'hala': 'hâlâ',
    'pekala': 'pekâlâ',
    'birşey': 'bir şey',
    'herşey': 'her şey',
    'farketmek': 'fark etmek',
    'terketmek': 'terk etmek',
    'boşvermek': 'boş vermek',
    'sağolmak': 'sağ ol',
    'aşık': 'âşık',
    'ala': 'âlâ',
    'çin': 'Çin',
    'amerika': 'Amerika',
    'amerikan': 'Amerikan',
    'fbi': 'FBI',
    'dna': 'DNA',
    'cia': 'CIA',
    'londra': 'Londra',
    'adana': 'Adana',
    'fransız': 'Fransız',
    'avrupa': 'Avrupa',
    'meksika': 'Meksika',
    'japon': 'Japon',
    'hindistan': 'Hindistan',
    'fransa': 'Fransa',
    'afrika': 'Afrika',
    'tv': 'TV',
    'noel': 'Noel',
    'hikaye': 'hikâye',
    'imkan': 'imkân',
    'dükkan': 'dükkân',
    'kağıt': 'kâğıt',
    'mahkum': 'mahkûm',
    'rüzgar': 'rüzgâr',
    'şikayet': 'şikâyet',
    'zeka': 'zekâ',
    'hakim': 'hâkim',
    'mekan': 'mekân',
    'kabus': 'kâbus',
    'bekar': 'bekâr',
    'inkar': 'inkâr',
  };
  static final Set<String> _set = {};
  static final ValueNotifier<int> version = ValueNotifier(0);
  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    final p = await Prefs.getInstance();
    _set.addAll([for (final k in p.getStringList(_key) ?? const <String>[]) _renamed[k] ?? k]);
    _loaded = true;
    version.value++;
  }

  static bool contains(String key) => _set.contains(key);

  static Future<void> toggle(String key) async {
    if (!_set.remove(key)) _set.add(key);
    version.value++;
    final p = await Prefs.getInstance();
    await p.setStringList(_key, _set.toList());
  }
}
