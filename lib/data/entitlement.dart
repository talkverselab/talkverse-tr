import 'package:flutter/material.dart';

import '../services/dialogue_service.dart';
import 'account.dart';
import 'purchase.dart';
import '../screens/paywall_screen.dart';

/// 이용권 — Talkverse 계정 이용권(lang 'tr', auth.talkverse.uk) OR 이 기기에서 산·복원한 스토어 구매(lang_tr_*·all_*).
/// 무료/유료 범위 = ~/talkverse/PAYWALL_SPEC.md §2(2026-11-23): 회화는 편의 free 표시(L1 절반 · L2~L4 다섯 편씩, 12-03 개정)와 옛 이야기 L1 ·문법 1~2스텝·언어감각 S1~S5 는 무료(11-29 전 언어 통일).
class Entitlement {
  Entitlement._();
  static const lang = 'tr';
  static bool get premium => Account.has(lang) || Account.has('all') || Purchase.owns(lang); // 다른 기기에서 산 종합 이용권(all)도(uz 와 같음)

  static Future<void> showPaywall(BuildContext context) => PaywallScreen.show(context);

  /// 회화 편이 무료인가 — 편 파일의 free 표시(L1 절반 · L2~L4 다섯 편씩, 사용자 12-03)와 옛 이야기 L1. 무료 편 목록 = data/review/free_episodes_tr.json.
  static bool freeEpisode(Dialogue d) => d.region == 'L1' || d.free;

  /// 회화 첫 화면 카드(첫 대사와 그림이 보인다)에 올릴 편 — 마지막으로 연 편, 없거나 잠겼으면 [region] 의 열린 첫 편, 그것도 없으면 아무 열린 편(2026-12-29).
  static Dialogue? cardDialogue(List<Dialogue> all, String? lastId, String region) {
    final open = [for (final d in all) if (premium || freeEpisode(d)) d];
    return open.where((d) => d.id == lastId).firstOrNull ?? open.where((d) => d.region == region).firstOrNull ?? open.firstOrNull;
  }

  /// 잠긴 곳을 누를 때 — 무료거나 이용권이 있으면 true, 아니면 결제 화면을 띄우고 산 뒤에 다시 판정.
  static Future<bool> allow(BuildContext context, bool free) async {
    if (free || premium) return true;
    await showPaywall(context);
    return premium;
  }
}
