#!/bin/zsh
# tr 화면 찍기: 미리 빌드 → 차례 기다리기 → 켜기 → 찍기(25분 제한) → 끄기 → done (NOTICES 12-09 22:50)
cd "$(dirname "$0")/.."
U=F31F852B-262C-4F8C-9AF6-801243D48582
OUT=${1:?찍은 PNG 를 둘 폴더}
W=~/talkverse/READY/shots/wait_turn.sh
export PATH=/opt/homebrew/bin:$PATH
mkdir -p "$OUT"; ls "$OUT"/*.png >/dev/null 2>&1 && { echo "폴더에 PNG 가 이미 있음 — 빈 폴더를 주세요"; exit 2; }
echo "== 미리 빌드 $(date +%H:%M)"
flutter build ios --simulator --debug -t ${SHOTS_TEST:-integration_test/review_shots_test.dart} > $OUT.prebuild.log 2>&1 || { echo "미리 빌드 실패"; tail -20 $OUT.prebuild.log; exit 1; }
echo "== 줄 서기 $(date +%H:%M)"
$W tr || exit 1
fin() {
  xcrun simctl shutdown $U 2>/dev/null
  for i in {1..30}; do xcrun simctl list devices | grep -q "$U) (Shutdown)" && break; sleep 2; done
  $W tr done; echo "== 끝 $(date +%H:%M)"
}
trap fin EXIT
trap 'exit 1' INT TERM
F=$(df -g /System/Volumes/Data | tail -1 | awk '{print $4}')
[ "$F" -lt 10 ] && { echo "디스크 ${F}GB — 10GB 미만이라 멈춤"; exit 3; }
sleep 20
xcrun simctl boot $U; xcrun simctl bootstatus $U -b >/dev/null || exit 1
echo "== 찍기 $(date +%H:%M) 디스크 ${F}GB"
SHOT_DISPLAY=1 python3 tools/pane_shots.py $U $OUT ${SHOTS_TEST:-integration_test/review_shots_test.dart} > $OUT.drive.log 2>&1 &
P=$!
( sleep 1500; kill $P 2>/dev/null; pkill -P $P 2>/dev/null; echo "25분 넘어 끊음" >> $OUT.drive.log ) &
K=$!
wait $P; R=$?
kill $K 2>/dev/null
echo "== drive 종료 $R · 찍은 장 $(ls $OUT/*.png 2>/dev/null | wc -l) · SKIP $(grep -c SKIP: $OUT.drive.log)"
