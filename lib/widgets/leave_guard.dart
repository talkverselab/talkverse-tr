import 'package:flutter/material.dart' hide Text;

import '../core/l10n.dart';
import '../core/tr_text.dart';

/// 진행 중인 시험·연습에서 뒤로 가기(안드로이드 뒤로 단추·밀어서 닫기)를 누르면 한 번 묻는다(외부 리뷰 12-13 — PopScope).
/// [active] 가 false 면 그냥 닫힌다.
class LeaveGuard extends StatelessWidget {
  final bool active;
  final Widget child;
  const LeaveGuard({super.key, required this.active, required this.child});

  @override
  Widget build(BuildContext context) => PopScope(
        canPop: !active,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          final leave = await showDialog<bool>(
            context: context,
            builder: (c) => AlertDialog(
              content: Text(tr('그만할까요? 이번 회차에서 푼 것은 결과에 남지 않아요.')),
              actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('계속하기'))),
                FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(tr('그만하기'))),
              ],
            ),
          );
          if (leave == true && context.mounted) Navigator.of(context).pop();
        },
        child: child,
      );
}
