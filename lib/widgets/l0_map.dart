import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart' hide Text;

import '../core/embed_env.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../core/tr_text.dart';
import '../services/script_sync.dart';

/// L0 상황 지도(uk L0_MAP_GUIDE 12-13, 본보기 = 한국어앱 `features/l0/l0_map.dart`).
/// 장소 = `assets/data/map_places.json`(ko 와 같은 id·자리, 서버 원고가 있으면 그것).
/// 바탕: 승인된 그림 지도 `assets/images/map/l0_town.jpg` 가 앱에 있으면 그 위 ix·iy 자리, 없으면 코드로 그린 동네(_TownPainter) 위 x·y 자리.
/// tr 은 지금 그림이 없다(서버 그림 학교 지붕에 국기 — 가이드대로 코드 지도로 낸다). 그림을 넣고 pubspec 에 올리면 그대로 그림 지도가 된다.

/// 번역 뽑기용(tools/i18n/extract_ui.py 는 dart 글자만 본다) — 장소 이름·상황 묶음 이름은 json 에서 오므로 여기 적어 둔다.
/// map_places.json·tr_l0_bundles.json 의 이름을 바꾸면 여기도 고친다(시험이 확인한다).
const l0MapStrings = <String>[
  // 장소
  '우리 집', '동네 가게', '카페', '회사', '학교', '지하철역', '식당', '병원', '공원', '버스 정류장',
  // 상황 묶음
  '첫 인사', '짧은 대답', '내 소개', '카페에서 주문', '가게에서 사기', '구경하기', '식당에서', '어디 가요?', '버스를 기다리며',
  '회사에서', '일 이야기', '괜찮아요?', '우리 집', '가족 소식', '친구와 이야기', '공원 산책', '수업 시간', '물건 찾기',
];

/// 동네 지도의 장소 하나. [x]·[y] = 코드 지도 자리, [ix]·[iy] = 그림 지도 자리(0~1).
class L0Place {
  final String id, name, emoji;
  final double x, y;
  final double? ix, iy;
  const L0Place(this.id, this.name, this.emoji, this.x, this.y, [this.ix, this.iy]);

  /// 그림 지도면 ix·iy(없으면 x·y), 코드 지도면 x·y.
  Offset at({required bool image}) => image ? Offset(ix ?? x, iy ?? y) : Offset(x, y);

  static List<L0Place> parse(String raw) => [
    for (final p in ((jsonDecode(raw) as Map<String, dynamic>)['places'] as List).cast<Map<String, dynamic>>())
      L0Place(
        p['id'] as String,
        p['name'] as String,
        p['emoji'] as String? ?? '📍',
        (p['x'] as num).toDouble(),
        (p['y'] as num).toDouble(),
        (p['ix'] as num?)?.toDouble(),
        (p['iy'] as num?)?.toDouble(),
      ),
  ];

  static Future<List<L0Place>>? _f;
  static void clear() => _f = null;

  static Future<List<L0Place>> load() => _f ??= ScriptSync.instance.load('map_places.json').then(parse).catchError((Object _) => const <L0Place>[]);

  /// 그림 지도 파일 — 앱에 있을 때만 쓴다(읽히면 그림 + ix·iy, 못 읽으면 코드 지도 + x·y). 12-13 uk 가 깃발 지운 서버 그림을 넣음.
  static const townAsset = 'assets/images/map/l0_town.jpg';
}

/// 핀·이름표 자리 계산 결과(지도 크기 + 장소마다 핀 칸·이름표 칸).
class L0MapLayout {
  final double width, height, pin;
  final List<Rect> pins; // 핀 칸(동그라미 + 오른쪽 위 숫자 딱지)
  final List<Rect> labels;
  final bool ok; // 겹침 없이 다 놓였는가
  const L0MapLayout(this.width, this.height, this.pin, this.pins, this.labels, this.ok);
}

/// 핀 크기 — 누르기 좋게 44pt 이상(외부 리뷰 12-13).
const double l0MinPin = 44;
const double _badgeTop = 6, _badgeRight = 10;

/// 이름표가 지도 가장자리(둥근 모서리)에 붙지 않게 띄우는 거리.
const double _edge = 4;

/// 핀·이름표를 서로 겹치지 않게 놓는다(vi 7df0bf1f 「핀 44pt·이름표 겹침 없앰」을 더 일반화).
/// 이름표는 핀 아래 → 위 → 오른쪽 → 왼쪽 → 비스듬히 차례로 빈 곳을 찾는다.
/// 다 못 놓으면 지도를 키운다 — 코드 지도는 먼저 세로를 늘리고(그림은 비율 3:2 고정), 그래도 안 되면 가로를 넓혀 옆으로 밀어 보게 한다.
L0MapLayout layoutL0Map({required double available, required List<Offset> at, required List<Size> labels, required bool image}) {
  final ratios = image ? const [1.5] : const [1.5, 1.3, 1.15, 1.0, 0.9, 0.8, 0.72];
  L0MapLayout? last;
  for (var w = math.max(available, 200.0); w <= math.max(available, 200.0) + 1600; w += 40) {
    for (final r in ratios) {
      final l = _tryLayout(w, w / r, at, labels);
      if (l.ok) return l;
      last = l;
    }
  }
  return last!;
}

L0MapLayout _tryLayout(double w, double h, List<Offset> at, List<Size> labels) {
  final pin = (w / 10).clamp(l0MinPin, 56.0);
  final pins = <Rect>[];
  for (final p in at) {
    final cx = (p.dx * w).clamp(pin / 2 + 2, w - pin / 2 - _badgeRight - 2);
    final cy = (p.dy * h).clamp(pin / 2 + _badgeTop + 2, h - pin / 2 - 2);
    pins.add(Rect.fromLTRB(cx - pin / 2, cy - pin / 2 - _badgeTop, cx + pin / 2 + _badgeRight, cy + pin / 2));
  }
  bool hits(Rect a, Rect b) => a.inflate(1).overlaps(b);
  for (var i = 0; i < pins.length; i++) {
    for (var j = i + 1; j < pins.length; j++) {
      if (hits(pins[i], pins[j])) return L0MapLayout(w, h, pin, pins, const [], false);
    }
  }
  final placed = <Rect>[];
  var ok = true;
  for (var i = 0; i < pins.length; i++) {
    final s = labels[i];
    final pb = pins[i];
    final c = Rect.fromLTWH(pb.left, pb.top + _badgeTop, pin, pin); // 동그라미
    final cands = <Offset>[
      Offset(c.center.dx - s.width / 2, c.bottom + 2), // 아래
      Offset(c.center.dx - s.width / 2, pb.top - 2 - s.height), // 위
      Offset(pb.right + 2, c.center.dy - s.height / 2), // 오른쪽
      Offset(c.left - 2 - s.width, c.center.dy - s.height / 2), // 왼쪽
      Offset(c.left, c.bottom + 2), // 아래 오른쪽으로
      Offset(c.right - s.width, c.bottom + 2), // 아래 왼쪽으로
      Offset(c.left, pb.top - 2 - s.height), // 위 오른쪽으로
      Offset(c.right - s.width, pb.top - 2 - s.height), // 위 왼쪽으로
    ];
    Rect? best;
    for (final o in cands) {
      final r = Rect.fromLTWH(o.dx.clamp(_edge, math.max(_edge, w - _edge - s.width)), o.dy.clamp(_edge, math.max(_edge, h - _edge - s.height)), s.width, s.height);
      if (r.right > w - _edge + 0.01 || r.bottom > h - _edge + 0.01) continue;
      if (pins.any((p) => hits(r, p)) || placed.any((p) => hits(r, p))) continue;
      best = r;
      break;
    }
    if (best == null) {
      ok = false;
      best = Rect.fromLTWH(cands.first.dx.clamp(0.0, math.max(0.0, w - s.width)), cands.first.dy.clamp(0.0, math.max(0.0, h - s.height)), s.width, s.height);
    }
    placed.add(best);
  }
  return L0MapLayout(w, h, pin, pins, placed, ok);
}

const _labelMax = 104.0;
const _labelPadH = 6.0, _labelPadV = 2.0;
const _labelStyle = TextStyle(fontSize: 11.5, height: 1.15, fontWeight: FontWeight.w800, color: AppColors.sumi);

/// L0 상황 지도 — 장소 핀(끝낸 묶음/묶음 수). 핀이나 이름표를 누르면 [onTap].
/// 바탕: [image] 를 주지 않으면 그림 지도 파일을 읽어 보고, 읽히면 그림, 아니면 코드로 그린 동네.
class L0PlaceMap extends StatefulWidget {
  final List<L0Place> places;
  final Map<String, int> done; // 장소별 끝낸 묶음 수
  final Map<String, int> total; // 장소별 묶음 수
  final bool? image; // 그림 지도를 쓸지(null = 파일이 있으면)
  final void Function(L0Place) onTap;
  const L0PlaceMap({super.key, required this.places, required this.done, required this.total, required this.onTap, this.image});

  @override
  State<L0PlaceMap> createState() => _L0PlaceMapState();
}

class _L0PlaceMapState extends State<L0PlaceMap> {
  bool _found = false;
  ImageStream? _stream;
  ImageStreamListener? _listener;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.image != null || _stream != null) return;
    // 그림 지도 파일이 앱에 있는지 — 없으면 오류를 조용히 받고 코드 지도 그대로
    _listener = ImageStreamListener((_, _) {
      if (mounted && !_found) setState(() => _found = true);
    }, onError: (_, _) {});
    _stream = AssetImage(assetPath(L0Place.townAsset)).resolve(createLocalImageConfiguration(context))..addListener(_listener!);
  }

  @override
  void dispose() {
    if (_listener != null) _stream?.removeListener(_listener!);
    super.dispose();
  }

  List<L0Place> get places => widget.places;
  Map<String, int> get done => widget.done;
  Map<String, int> get total => widget.total;
  bool get image => widget.image ?? _found;
  void onTap(L0Place p) => widget.onTap(p);

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final style = DefaultTextStyle.of(context).style.merge(_labelStyle);
      final scaler = MediaQuery.textScalerOf(context);
      final dir = Directionality.of(context);
      final names = [for (final p in places) tr(p.name)];
      final sizes = <Size>[];
      for (final n in names) {
        final tp = TextPainter(
          text: TextSpan(text: n, style: style),
          textAlign: TextAlign.center,
          textDirection: dir,
          textScaler: scaler,
        )..layout(maxWidth: _labelMax - _labelPadH * 2);
        sizes.add(Size(tp.width.ceilToDouble() + 1 + _labelPadH * 2, tp.height.ceilToDouble() + 1 + _labelPadV * 2));
        tp.dispose();
      }
      final avail = c.maxWidth.isFinite ? c.maxWidth : 360.0;
      final l = layoutL0Map(
        available: avail,
        at: [for (final p in places) p.at(image: image)],
        labels: sizes,
        image: image,
      );
      // 테두리는 앞쪽 장식으로(뒤쪽 장식은 테두리만큼 안쪽을 줄여 자리 계산과 어긋난다)
      final map = ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          key: const ValueKey('l0-map-canvas'),
          width: l.width,
          height: l.height,
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.line),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: image
                    ? Image.asset(
                        assetPath(L0Place.townAsset),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const CustomPaint(painter: _TownPainter()),
                      )
                    : const CustomPaint(painter: _TownPainter()),
              ),
              for (final (i, p) in places.indexed) ...[
                Positioned.fromRect(
                  rect: l.pins[i],
                  child: _Pin(place: p, size: l.pin, done: done[p.id] ?? 0, total: total[p.id] ?? 0, onTap: () => onTap(p)),
                ),
                Positioned(
                  left: l.labels[i].left,
                  top: l.labels[i].top,
                  width: l.labels[i].width,
                  child: GestureDetector(
                    key: ValueKey('l0-pin-label-${p.id}'),
                    onTap: () => onTap(p),
                    child: ExcludeSemantics(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: _labelPadH, vertical: _labelPadV),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.92), borderRadius: BorderRadius.circular(8)),
                        child: Text(names[i], textAlign: TextAlign.center, style: _labelStyle),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
      // 좁은 화면에서 지도를 넓혀야 이름표가 겹치지 않으면 옆으로 밀어 본다
      return l.width > avail + 0.5 ? SingleChildScrollView(scrollDirection: Axis.horizontal, child: map) : Align(alignment: Alignment.topCenter, child: map);
    },
  );
}

/// 동네 바탕(코드 그림, ko 와 같음) — 잔디, 큰길 두 줄·골목, 아래쪽 강, 건물 블록, 나무.
class _TownPainter extends CustomPainter {
  const _TownPainter();
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    canvas.drawRect(Offset.zero & s, Paint()..color = const Color(0xFFEAF4E4));
    // 건물 블록(옅은 색 사각형)
    final blocks = <(double, double, double, double, int)>[
      (0.04, 0.08, 0.26, 0.30, 0xFFFFF1DC),
      (0.32, 0.06, 0.20, 0.26, 0xFFE3EEFF),
      (0.58, 0.08, 0.20, 0.26, 0xFFFBE4E8),
      (0.80, 0.06, 0.17, 0.28, 0xFFEDE7FB),
      (0.04, 0.50, 0.30, 0.22, 0xFFE6F3F0),
      (0.58, 0.48, 0.22, 0.22, 0xFFFFF1DC),
      (0.82, 0.48, 0.16, 0.24, 0xFFE3EEFF),
    ];
    for (final (x, y, bw, bh, col) in blocks) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x * w, y * h, bw * w, bh * h), Radius.circular(w * 0.015)), Paint()..color = Color(col));
    }
    // 강(아래)
    final river = Path()
      ..moveTo(0, h * 0.93)
      ..cubicTo(w * 0.3, h * 0.88, w * 0.6, h * 1.0, w, h * 0.92)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(river, Paint()..color = const Color(0xFFBFE0F2));
    // 길
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = h * 0.07
      ..strokeCap = StrokeCap.round;
    final edge = Paint()
      ..color = const Color(0xFFD8DEE6)
      ..strokeWidth = h * 0.07 + 2
      ..strokeCap = StrokeCap.round;
    final lines = <(Offset, Offset)>[
      (Offset(0, h * 0.42), Offset(w, h * 0.42)),
      (Offset(0, h * 0.78), Offset(w, h * 0.78)),
      (Offset(w * 0.30, 0), Offset(w * 0.30, h * 0.9)),
      (Offset(w * 0.56, 0), Offset(w * 0.56, h * 0.9)),
      (Offset(w * 0.79, h * 0.42), Offset(w * 0.79, h * 0.78)),
    ];
    for (final (a, b) in lines) {
      canvas.drawLine(a, b, edge);
    }
    for (final (a, b) in lines) {
      canvas.drawLine(a, b, road);
    }
    // 가운데 점선(큰길)
    final dash = Paint()
      ..color = const Color(0xFFF2C14E)
      ..strokeWidth = 1.5;
    for (var x = 0.0; x < w; x += 14) {
      canvas.drawLine(Offset(x, h * 0.42), Offset(math.min(x + 7, w), h * 0.42), dash);
    }
    // 나무
    final tree = Paint()..color = const Color(0xFF9FD3A1);
    final r = w * 0.018;
    for (final (x, y) in const [(0.08, 0.86), (0.14, 0.84), (0.22, 0.87), (0.44, 0.86), (0.50, 0.84), (0.88, 0.84), (0.95, 0.86), (0.40, 0.66), (0.46, 0.70), (0.26, 0.20), (0.53, 0.30)]) {
      canvas.drawCircle(Offset(x * w, y * h), r, tree);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// 핀 — 동그라미(누르는 칸 [size] ≥ 44) + 오른쪽 위 「끝낸 묶음/묶음 수」 딱지.
class _Pin extends StatelessWidget {
  final L0Place place;
  final double size;
  final int done, total;
  final VoidCallback onTap;
  const _Pin({required this.place, required this.size, required this.done, required this.total, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final all = total > 0 && done >= total;
    return Semantics(
      button: true,
      label: '${tr(place.name)} $done/$total',
      child: GestureDetector(
        key: ValueKey('l0-pin-${place.id}'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ExcludeSemantics(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                top: _badgeTop,
                width: size,
                height: size,
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: all ? AppColors.matcha : AppColors.sumi, width: 2),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.16), blurRadius: 6, offset: const Offset(0, 2))],
                  ),
                  child: Text(place.emoji, style: TextStyle(fontSize: size * 0.46)),
                ),
              ),
              if (total > 0)
                Positioned(
                  right: 0,
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                    decoration: BoxDecoration(
                      color: done > 0 ? AppColors.matcha : AppColors.muted,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.white, width: 1.5),
                    ),
                    child: Text(
                      '$done/$total',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
