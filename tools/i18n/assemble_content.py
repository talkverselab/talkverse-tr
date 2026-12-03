#!/usr/bin/env python3
"""뜻풀이 번역 조각을 검사해 원고로 모은다 — data/i18n/content_work/<코드>/c*.json({번호: 번역}) → data/i18n/content_tr/<코드>/<갈래>.json({한국어: 번역}).
  python3 tools/i18n/assemble_content.py <코드> [c03 c04 …]   # 조각 이름을 주면 그 조각만 검사(번호가 빠짐없는지 포함)
검사: 번호 집합 · {name} 같은 자리표 집합 · 번역에 한글(가-힣·자모)이 남았는지. 어긋나면 「문제」와 종료 코드 1(통과한 번호는 그래도 원고에 들어간다)."""
import json, re, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from chunks_content import items, ROOT
code, only = sys.argv[1], sys.argv[2:]
HAN, PH = re.compile('[가-힣ㄱ-ㅎㅏ-ㅣ]'), re.compile(r'\{[^{}]*\}')
phk = lambda x: '|' + x.rsplit('|', 1)[1] if '|' in x else x  # {낱말|번호} 색칠 표시는 안의 낱말이 번역되므로 번호만 견준다
src = {i: (a, r['ko']) for i, a, r in items()}
bad, tr = [], {}
for p in sorted((ROOT / f'data/i18n/content_work/{code}').glob('[cm]*.json')):
    if only and p.stem not in only: continue
    try: got = json.loads(p.read_text(encoding='utf-8'))
    except Exception as e: bad.append(f'{p.name}: JSON 이 안 열림 — {e}'); continue
    cf = ROOT / (f'data/i18n/content_chunks_missing/{code}/{p.name}' if p.stem[0] == 'm' else f'data/i18n/content_chunks/{p.name}')
    if cf.exists():
        want = set(json.loads(cf.read_text(encoding='utf-8')))
        if want - set(got): bad.append(f'{p.name}: 빠진 번호 {len(want - set(got))}개 {sorted(want - set(got))[:8]}')
    for i, v in got.items():
        if i not in src: bad.append(f'{p.name} {i}: 원본에 없는 번호'); continue
        a, ko = src[i]
        if not isinstance(v, str): bad.append(f'{i}: 문자열이 아님'); continue
        if v and HAN.search(PH.sub('', v)): bad.append(f'{i}: 한글이 남음 — {v!r}'); continue
        if v and sorted(map(phk, PH.findall(ko))) != sorted(map(phk, PH.findall(v))): bad.append(f'{i}: 자리표가 다름 — {ko!r} → {v!r}'); continue
        tr.setdefault(a, {})[ko] = v
dst = ROOT / f'data/i18n/content_tr/{code}'
dst.mkdir(parents=True, exist_ok=True)
n = 0
for a, m in tr.items():
    f = dst / f'{a}.json'
    old = json.loads(f.read_text(encoding='utf-8')) if f.exists() else {}
    old.update(m); n += len(m)
    f.write_text(json.dumps(old, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
if bad:
    print('문제', len(bad)); print('\n'.join(bad[:40])); sys.exit(1)
print(f'{code}: 통과 — {n}문장 · 빈 값 {sum(1 for m in tr.values() for v in m.values() if not v)}')
