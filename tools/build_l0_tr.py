#!/usr/bin/env python3
"""L0 자주 쓰는 문장 원고(data/l0/l0_tr.tsv: 터키어<TAB>한국어) → assets/data/sentences/tr_l0_sentences.json (독음은 rd_tr)."""
import json, os, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, f'{R}/tools')
from rd_tr import rd
dst = f'{R}/assets/data/sentences/tr_l0_sentences.json'
old = json.load(open(dst, encoding='utf-8'))
rows = [l.rstrip('\n').split('\t') for l in open(f'{R}/data/l0/l0_tr.tsv', encoding='utf-8') if l.strip()]
assert all(len(r) == 2 for r in rows)
old['sets'][0]['sentences'] = [{'id': 's%03d' % (i + 1), 'tl': t, 'rd': rd(t), 'ko': k} for i, (t, k) in enumerate(rows)]
json.dump(old, open(dst, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(len(rows))
