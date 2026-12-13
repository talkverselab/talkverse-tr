import 'package:flutter_test/flutter_test.dart';
import 'package:turkish_universe/services/dialogue_service.dart';

/// 토크버스 필수 회화(12-14): 편 파일의 `series` 태그만 보고 묶는다 — 태그를 빼면 묶음에서 내려간다.
void main() {
  Map<String, dynamic> ep(String id, {Object? series}) => {
        'id': id, 'region': 'R1', 'island': 'life', 'title': id,
        if (series != null) 'series': series,
        'turns': [
          {'num': 1, 'speaker': 'A', 'tl': 'Merhaba.', 'ko': '안녕.'}
        ],
      };
  test('series 값이 있으면 묶음, 비거나 없으면 묶음 아님', () {
    expect(DialogueService.fromEpisode(ep('a', series: '토크버스 필수 회화')).series, '토크버스 필수 회화');
    expect(DialogueService.fromEpisode(ep('b', series: '  ')).series, isNull);
    expect(DialogueService.fromEpisode(ep('c')).series, isNull);
  });
}
