#!/usr/bin/env python3
"""자료마다 누가 썼는지 적는다(uk 12-03). 앱에 실리는 자료(assets)·서버 원고에는 칸을 넣지 않고 목록(tsv)에만, 새 회화(data/dialogue_new)는 파일의 `written_by` 칸에도.
  c = Claude 밑글 그대로 · cg = Claude 밑글 + 바꿔쓰기 모델 · x = 다른 모델이 쓴 옛 회화 · h = 사람이 씀/고쳐 씀 · ? = 모름(추측하지 않음)
  python3 tools/mark_written_by.py [목록.tsv]   # 목록을 주면 편 목록(id·구간·줄 수·written_by·앱)도 쓴다 — 저장소 밖에 둘 것
근거(HANDOFF): 앱 회화 181편 = 다른 모델이 대사를 전부 새로 씀(11-19 · 11-22 · 11-23) · 새 회화 110편·L0 문장·언어감각 대화·문법 한 장 = Claude."""
import glob, json, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
LV = {'R0': 'L1', 'R1': 'L1', 'R2': 'L2', 'R3': 'L3'}
rows = []

def mark(p, by):
    d = json.loads(p.read_text(encoding='utf-8'))
    if 'assets' in p.parts: return d  # 앱에 실리는 자료·서버 원고에는 칸을 넣지 않는다(uk 12-03, 공개 주소로 열림) — 목록(tsv)에만 적는다
    if d.get('written_by') != by:
        d = {k: v for k, v in d.items() if k != 'written_by'}
        out, done = {}, False
        for k, v in d.items():  # 본문(turns 등 큰 칸) 앞에 둔다
            if not done and isinstance(v, (list, dict)) and k not in ('_meta', 'review', 'domain', 'speakers', 'flags', 'expressions'):
                out['written_by'] = by; done = True
            out[k] = v
        if not done: out['written_by'] = by
        raw = p.read_text(encoding='utf-8')
        indent = None if '\n' not in raw.strip() else (1 if '\n "' in raw else 2)
        p.write_text(json.dumps(out, ensure_ascii=False, indent=indent) + ('\n' if raw.endswith('\n') else ''), encoding='utf-8')
        d = out
    return d

for f in sorted(glob.glob(str(ROOT / 'assets/data/dialogues/R[0-9]/*/*.json'))):
    p = Path(f); d = mark(p, 'x')
    rows.append((d['id'], LV.get(p.parts[-3], '?'), len(d['turns']), 'x', 'y'))
for f in sorted(glob.glob(str(ROOT / 'data/dialogue_new/R[0-9]/*/*.json'))):
    p = Path(f); d = json.loads(p.read_text(encoding='utf-8'))  # 만들 때 build_new_dialogues.py 가 적는다
    rows.append((d['id'], 'L' + p.parts[-3][1], len(d['turns']), d.get('written_by', '?'), 'n'))

def count(o):  # 터키어 줄 수(tl 칸)
    if isinstance(o, dict): return ('tl' in o) + sum(count(v) for v in o.values())
    if isinstance(o, list): return sum(count(v) for v in o)
    return 0

for rel, by, lv in [('assets/data/dialogues/L1.json', 'x', 'L1'), ('assets/data/sentences/tr_l0_sentences.json', 'c', 'L0'),
                    ('assets/data/grammar/sense_course.json', 'c', '-'), ('assets/data/grammar/points_tr.json', 'c', '-'),
                    ('assets/data/grammar/lesson1.json', '?', '-'), ('assets/data/vocab/travel_expressions.json', '?', '-'),
                    ('assets/data/vocab/travel_words.json', '?', '-')]:
    d = mark(ROOT / rel, by)
    rows.append((rel.split('/')[-1], lv, count(d), by, 'y'))
if len(sys.argv) > 1:
    Path(sys.argv[1]).write_text('id\t구간\t줄 수\twritten_by\t앱\n' + ''.join('\t'.join(map(str, r)) + '\n' for r in rows), encoding='utf-8')
from collections import Counter
print('글쓴이 표시 —', ' · '.join(f'{k} {v}' for k, v in sorted(Counter(r[3] for r in rows).items())), f'(행 {len(rows)})')
