#!/usr/bin/env python3
"""번역 담당에게 줄 번호 붙인 조각을 만든다 — data/i18n/ui_src.json → data/i18n/parts/p<N>.json({"s0001": 한국어…, "t0001": 틀…}).
  python3 tools/i18n/parts_ui.py [--missing <코드> | --redo <코드>]   # --missing: 그 언어 번역 원고에 없는(또는 빈) 항목만 · --redo: 전부 다시(지금 번역을 old 로 붙임)
번역 담당은 같은 번호로 번역만 써서 data/i18n/work/<코드>/p<N>.json 에 두고, tools/i18n/assemble_ui.py <코드> 가 원고로 모은다."""
import json, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
src = json.loads((ROOT / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))
items = [(f's{i:04d}', k) for i, k in enumerate(src['s'], 1)] + [(f't{i:04d}', k) for i, k in enumerate(src['t'], 1)]
out = ROOT / 'data/i18n/parts'
if '--missing' in sys.argv:
    code = sys.argv[sys.argv.index('--missing') + 1]
    have = json.loads((ROOT / f'data/i18n/tr/{code}.json').read_text(encoding='utf-8'))
    items = [(i, k) for i, k in items if k not in have['s'] and k not in have['t']]
    out = ROOT / f'data/i18n/parts_missing/{code}'
if '--redo' in sys.argv:
    # 다시 옮기기(더 나은 모델로): 지금 번역을 「old」로 붙여 준다. 앱이 원래 갖고 있던 영어·일본어 문구(l10n_dict.dart)는 그대로 두므로 뺀다.
    import re
    code = sys.argv[sys.argv.index('--redo') + 1]
    have = json.loads((ROOT / f'data/i18n/tr/{code}.json').read_text(encoding='utf-8'))
    dart = (ROOT / 'lib/core/l10n_dict.dart').read_text(encoding='utf-8')
    name = {'en': 'kDictEn', 'ja': 'kDictJa'}.get(code)
    keep = set()
    if name:
        body = dart.split(f'{name} = {{', 1)[1].split('\n};', 1)[0]
        keep = {m.group(1).replace("\\'", "'") for m in re.finditer(r"^\s*'((?:[^'\\]|\\.)*)':", body, re.M)}
    items = [(i, {'ko': k, 'old': have['s'].get(k) or have['t'].get(k) or ''}) for i, k in items if k not in keep]
    out = ROOT / f'data/i18n/parts_redo/{code}'
out.mkdir(parents=True, exist_ok=True)
for f in out.glob('p*.json'): f.unlink()
N = 190
for n in range(0, len(items), N):
    (out / f'p{n // N + 1}.json').write_text(json.dumps(dict(items[n:n + N]), ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
print('항목', len(items), '조각', (len(items) + N - 1) // N, '→', out.relative_to(ROOT))
