#!/usr/bin/env python3
"""검토한 낱말 기본형(data/lemmas_tr.json)을 공개 회화 편의 턴에 넣는다. 문장·뜻은 안 바꾼다.

  python3 tools/apply_lemmas.py --check   # 글이 바뀌어 다시 볼 줄·단어장에 없는 기본형만 센다(아무것도 안 바꿈)
  python3 tools/apply_lemmas.py           # assets/data/dialogues/R*/ 에 넣는다

⚠ 넣는 때 = 다음 빌드(75~)를 만들 때. 깔린 빌드 74 는 낱말 그림을 순위로도 찾아서, 서버에 먼저 올리면 엉뚱한 그림이 붙는다.
data/lemmas_tr.json: 「편id#줄(0부터)」 → {num, tl(검토할 때의 글), lemmas[[표면형, 기본형, '']]}. 글이 달라진 줄은 넣지 않는다.
"""
import csv
import glob
import json
import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
L = json.load(open(ROOT / 'data/lemmas_tr.json', encoding='utf-8'))
vocab = {r['word'] for r in csv.DictReader(open(ROOT / 'assets/data/freq/lang_es_top.csv', encoding='utf-8')) if r['region'] != 'x'}
ids = set(json.load(open(ROOT / 'assets/data/dialogues/_release.json', encoding='utf-8'))['ids'])
done = 0
stale, gone = [], set()
for f in sorted(glob.glob(str(ROOT / 'assets/data/dialogues/R*/*/*.json'))):
    ep = os.path.basename(f)[:-5]
    if ep not in ids:
        continue
    d = json.load(open(f, encoding='utf-8'))
    for i, t in enumerate(d['turns']):
        x = L.get(f'{ep}#{i}')
        if not x or x['tl'] != t['tl'] or x['num'] != t.get('num'):
            stale.append(f'{ep}#{i}')
            t.pop('lemmas', None)
            continue
        gone |= {l[1] for l in x['lemmas'] if l[1] not in vocab}
        t['lemmas'] = [l for l in x['lemmas'] if l[1] in vocab]
        done += 1
    if '--check' not in sys.argv:
        open(f, 'w', encoding='utf-8').write(json.dumps(d, ensure_ascii=False, indent=1) + '\n')
print(f'줄 {done} · 다시 볼 줄 {len(stale)} {stale[:10]} · 단어장에 없는 기본형 {sorted(gone)}')
