import 'package:flutter_test/flutter_test.dart';
import 'package:turkish_universe/core/level_labels.dart';
import 'package:turkish_universe/services/usage.dart';

void main() {
  test('절벽 구간·회화·언어감각 화면 이름(VI_STANDARD §1·§2)', () {
    expect(['R1', 'R2', 'R3', 'R4', 'R5', 'conv'].map(cliffLabel), ['L0A', 'L0B', 'L1', 'L2', 'L3', 'conv']);
    expect(['R0', 'R1', 'R2', 'R3', 'R4'].map(levelLabel), ['L1', 'L1', 'L2', 'L3', 'L4']);
    expect(['L1', 'L10'].map(senseLabel), ['S1', 'S10']);
  });
  test('결제 화면 한 줄·환불 기준 문구', () {
    expect(Usage.storeRefundLine, '환불 심사 때 이용 기록이 스토어에 제공될 수 있습니다.');
    expect(Usage.refundLine(30), contains('30%'));
    expect(Usage.lang, 'tr');
  });
}
