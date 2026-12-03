#!/usr/bin/env python3
"""무료 편 표시 — `data/review/free_episodes_tr.json` 의 편에 `"free": true` 를 붙이고 나머지에서는 뗀다(사용자 12-03, 전 언어 공통).
무료 = L0 전부 · L1(R0·R1) 절반 · L2~L4 다섯 편씩. 편 파일은 서버 원고라, 목록을 고친 뒤 이 도구 → `tools/script_publish.py --publish` 하면 빌드 없이 바뀐다.
잠금 판정은 앱 `Entitlement.freeEpisode`(편의 free 만 봄, 옛 이야기 L1 은 늘 무료)."""
import glob, json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
free = {i for v in json.loads((ROOT / 'data/review/free_episodes_tr.json').read_text(encoding='utf-8')).values() if isinstance(v, list) for i in v}
seen, ch = set(), 0
for f in sorted(glob.glob(str(ROOT / 'assets/data/dialogues/R[0-4]/*/*.json'))):
    raw = Path(f).read_text(encoding='utf-8'); d = json.loads(raw)
    want = d['id'] in free; seen.add(d['id'])
    if bool(d.get('free')) == want: continue
    if want: d['free'] = True
    else: d.pop('free', None)
    Path(f).write_text(json.dumps(d, ensure_ascii=False, indent=1) + ('\n' if raw.endswith('\n') else ''), encoding='utf-8'); ch += 1
print('무료 편', len(free), '· 바꾼 파일', ch, '· 없는 id', sorted(free - seen))
