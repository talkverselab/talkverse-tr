#!/usr/bin/env python3
"""뜻풀이 번역 조각 — data/i18n/content_src/<갈래>.json → data/i18n/content_chunks/c<NN>.json({번호: {"ko": 한국어, "tl": 터키어(있으면)}}).
  python3 tools/i18n/chunks_content.py [--missing <코드>]
번호 = <갈래 머리글자><차례>(예: d0412). content_src 를 다시 뽑으면 번호가 바뀌므로 번역이 도는 동안에는 다시 뽑지 않는다.
번역 담당은 data/i18n/content_work/<코드>/c<NN>.json({번호: 번역})을 쓰고 assemble_content.py <코드> 가 원고(content_tr/<코드>/<갈래>.json)로 모은다."""
import json, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
AREAS = ['sentences', 'grammar', 'cliff', 'vocab', 'dialogues']
def items():
    for a in AREAS:
        for i, r in enumerate(json.loads((ROOT / f'data/i18n/content_src/{a}.json').read_text(encoding='utf-8')), 1):
            yield f'{a[0]}{i:04d}', a, r
if __name__ == '__main__':
    rows = list(items())
    out = ROOT / 'data/i18n/content_chunks'
    if '--missing' in sys.argv:
        code = sys.argv[sys.argv.index('--missing') + 1]
        have = set()
        for p in (ROOT / f'data/i18n/content_tr/{code}').glob('*.json'): have |= set(json.loads(p.read_text(encoding='utf-8')))
        rows = [x for x in rows if x[2]['ko'] not in have]
        out = ROOT / f'data/i18n/content_chunks_missing/{code}'
    out.mkdir(parents=True, exist_ok=True)
    pre = 'm' if '--missing' in sys.argv else 'c'  # 빠진 것만 낸 조각은 m — 전체 조각(c)과 이름이 안 겹치게
    for f in out.glob('[cm]*.json'): f.unlink()
    N = 300
    for n in range(0, len(rows), N):
        (out / f'{pre}{n // N + 1:02d}.json').write_text(json.dumps({i: r for i, _, r in rows[n:n + N]}, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
    print('항목', len(rows), '조각', (len(rows) + N - 1) // N, '→', out.relative_to(ROOT))
