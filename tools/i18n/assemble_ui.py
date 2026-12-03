#!/usr/bin/env python3
"""번역 조각을 원고로 모으고 검사한다 — data/i18n/work/<코드>/p*.json({번호: 번역}) → data/i18n/tr/<코드>.json({"s": {한국어: 번역}, "t": {틀: 번역}}).
  python3 tools/i18n/assemble_ui.py <코드> [--partial]   # --partial: 끊긴 자리까지만 모은다(빠진 번호를 문제로 치지 않음)
검사(어긋나면 「문제」로 알리고 종료 코드 1): 번호가 원본과 같은 집합인지 · 자리표({0}…)가 원문과 같은지 · 번역에 한글이 남았는지 · 줄바꿈 수.
이미 있는 원고에는 새 번호만 더한다(같은 문장은 새 번역이 이긴다)."""
import glob, json, re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
code = sys.argv[1]
HAN, PH = re.compile('[가-힣]'), re.compile(r'\{\d+\}')
src = json.loads((ROOT / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))
ids = {f's{i:04d}': k for i, k in enumerate(src['s'], 1)} | {f't{i:04d}': k for i, k in enumerate(src['t'], 1)}
got, bad = {}, []
for p in sorted(glob.glob(str(ROOT / f'data/i18n/work/{code}/p*.json'))):
    try:
        got.update(json.loads(Path(p).read_text(encoding='utf-8')))
    except Exception as e:
        bad.append(f'{Path(p).name}: JSON 이 안 열림 — {e}')
dst = ROOT / f'data/i18n/tr/{code}.json'
out = json.loads(dst.read_text(encoding='utf-8')) if dst.exists() else {'s': {}, 't': {}}
want = set(ids) if not dst.exists() else {i for i, k in ids.items() if k not in out['s'] and k not in out['t']}
miss, extra = sorted(want - set(got)), sorted(set(got) - set(ids))
if miss and '--partial' not in sys.argv: bad.append(f'빠진 번호 {len(miss)}개: {miss[:12]}')
if extra: bad.append(f'원본에 없는 번호 {len(extra)}개: {extra[:12]}')
for i, v in got.items():
    k = ids.get(i)
    if k is None: continue
    if not isinstance(v, str): bad.append(f'{i}: 문자열이 아님'); continue
    if v:
        if sorted(PH.findall(k)) != sorted(PH.findall(v)): bad.append(f'{i}: 자리표가 원문과 다름 — {k!r} → {v!r}')
        if HAN.search(v): bad.append(f'{i}: 한글이 남음 — {v!r}')
        if k.count('\n') != v.count('\n'): bad.append(f'{i}: 줄바꿈 수가 다름')
    out['s' if i[0] == 's' else 't'][k] = v
if bad:
    print('문제', len(bad)); print('\n'.join(bad[:40])); sys.exit(1)
dst.parent.mkdir(parents=True, exist_ok=True)
dst.write_text(json.dumps(out, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
empty = sum(1 for v in list(out['s'].values()) + list(out['t'].values()) if not v)
print(f'{code}: 통과 — 문장 {len(out["s"])} · 틀 {len(out["t"])} · 빈 값 {empty} → {dst.relative_to(ROOT)}')
