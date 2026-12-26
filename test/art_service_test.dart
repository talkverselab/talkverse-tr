import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:turkish_universe/services/art_service.dart';

/// 낱말 그림은 낱말이 정확히 맞을 때만 — 순위나 앞 글자가 같은 다른 낱말의 그림을 붙이지 않는다(uk 12-26).
void main() {
  final art = ArtService.instance
    ..setForTest(json.encode({
      'base': 'https://x/art/',
      'items': [
        {'word': 'şeref', 'rank': 1, 'key_512': 's.webp'},
        {'word': 'inşa', 'rank': 2, 'key_512': 'i.webp'},
        {'word': 'altı', 'rank': 3, 'key_512': 'a.webp'},
        {'word': 'ışık', 'rank': 4, 'key_512': 'k.webp'},
      ],
    }));

  test('낱말로만 찾는다', () async {
    expect(await art.urlFor('şeref'), 'https://x/art/s.webp');
    for (final w in ['yerleşmek', 'içki', 'Allah', 'şerefe']) {
      expect(await art.urlFor(w), isNull, reason: w);
      expect(art.urlForSync(w), isNull, reason: w);
    }
  });

  test('문장 속 낱말 — 글자가 다 같을 때만', () async {
    expect(await art.urlInText('İnşallah altın bulursun.'), isNull);
    expect((await art.urlInText('Saat altı, Işık açık.'))?.key, isIn(['altı', 'ışık'])); // 큰 I 는 ı 로 읽는다
  });

  test('장면 컷 — 줄 수에 맞춰 고르게 나눈다', () {
    List<int> cuts(int total, int c) => [for (var i = 1; i <= total; i++) ArtService.cutNo(i, total, c)];
    expect(cuts(7, 4), [1, 1, 2, 2, 3, 3, 4]);
    expect(cuts(8, 4), [1, 1, 2, 2, 3, 3, 4, 4]);
    expect(cuts(10, 4), [1, 1, 1, 2, 2, 3, 3, 3, 4, 4]);
    expect(cuts(12, 4), [1, 1, 1, 2, 2, 2, 3, 3, 3, 4, 4, 4]);
    expect(cuts(14, 4), [1, 1, 1, 1, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4]);
    expect(cuts(12, 6), [for (var i = 1; i <= 12; i++) (i + 1) ~/ 2]); // 컷이 줄의 반이면 옛 방식과 같다
  });

  test('장면 컷 — 빠진 컷은 가장 가까운 컷, 없으면 null', () {
    expect(ArtService.pickCut(const {}, 1, 8), isNull);
    expect(ArtService.pickCut(const {1: 'a', 2: 'b', 4: 'd'}, 5, 8), 'b');
    expect(ArtService.pickCut(const {1: 'a', 2: 'b', 4: 'd'}, 8, 8), 'd');
  });
}
