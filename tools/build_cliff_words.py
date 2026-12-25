#!/usr/bin/env python3
"""절벽 단어표를 확정 구간으로 다시 낸다(사용자 12-01 확정 · 12-03 「지금 바꿈」).
구간(기본형 + 접미사 단위 순위): L0 1~128 · L1 ~457 · L2 ~1,317 · L3 ~1,699 · L4 ~2,308. 그 뒤는 학습범위 밖(앱에 안 실음).
앱 구간 키: R1 = L0 · R2 = L1 · R3 = L2 · R4 = L3 · R5 = L4 · conv = 회화에만 나오는 말 · x = 「○○로 제외」(지우지 않고 표에 두되 화면에는 안 보임).

  python3 tools/build_cliff_words.py <확정 낱말 폴더>     # cliff_words_2308.json([낱말, 뜻]) · exc.json({낱말: 이유}) 이 있는 폴더(저장소 밖)

내는 것(둘은 같은 내용, 원본은 이 도구):
  assets/data/cliff/words_tr.json  — 앱이 읽는 표. 서버 원고(script_publish.py)라 올리면 빌드 없이 바뀐다.
  assets/data/freq/lang_es_top.csv — 도구(add_lemmas.py 등)가 읽는 옛 꼴.
뜻이 비어 있던 낱말은 data/review/write/cliff_gloss_add.tsv 에서 채운다. 품사·성은 옛 표에 있던 것을 잇는다."""
import csv, json, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
SRC = Path(sys.argv[1])
ENDS = [('R1', 'L0', 128), ('R2', 'L1', 457), ('R3', 'L2', 1317), ('R4', 'L3', 1699), ('R5', 'L4', 2308)]
words = json.loads((SRC / 'cliff_words_2308.json').read_text(encoding='utf-8'))
exc = json.loads((SRC / 'exc.json').read_text(encoding='utf-8'))
add = dict(l.split('\t') for l in (ROOT / 'data/review/write/cliff_gloss_add.tsv').read_text(encoding='utf-8').splitlines() if '\t' in l)
CSV = ROOT / 'assets/data/freq/lang_es_top.csv'
old = {r['word']: r for r in csv.DictReader(CSV.open(encoding='utf-8'))}
assert len(words) == ENDS[-1][2], len(words)
rows, seen = [], set()
for i, (u, g) in enumerate(words, 1):
    key, _, _ = next(e for e in ENDS if i <= e[2])
    o = old.get(u, {})
    r = {'rank': i, 'word': u, 'pos': 'suffix' if u.startswith('-') else (o.get('pos') or ''), 'ko': g or add.get(u, '') or o.get('ko', ''), 'region': 'x' if u in exc else key}
    if u in exc: r['why'] = exc[u]
    if o.get('gender'): r['gender'] = o['gender']
    rows.append(r); seen.add(u)
# 회화에만 나오는 말(옛 표의 conv) 가운데 새 표에 없는 것 — 순위 밖 번호를 그대로 둔다
import glob
lem = set()
for f in glob.glob(str(ROOT / 'assets/data/dialogues/**/*.json'), recursive=True):
    def walk(x):
        if isinstance(x, dict):
            for l in x.get('lemmas') or []:
                if isinstance(l, dict): lem.add(l.get('base') or l.get('b') or '')
                elif isinstance(l, list) and len(l) > 1: lem.add(l[1])
            for v in x.values(): walk(v)
        elif isinstance(x, list):
            for v in x: walk(v)
    walk(json.loads(Path(f).read_text(encoding='utf-8')))
# 옛 표의 회화 낱말 + 옛 표에는 있었지만 새 구간 밖이 된 말 가운데 회화에 나오는 것(낱말 칩이 뜻을 잃지 않게)
conv = [o for o in old.values() if o['word'] not in seen and (o['region'] == 'conv' or o['word'] in lem)]
for o in sorted(conv, key=lambda o: int(o['rank'])):
    rows.append({'rank': int(o['rank']) if o['region'] == 'conv' else 5000 + int(o['rank']), 'word': o['word'], 'pos': o.get('pos') or '', 'ko': o.get('ko', ''), 'region': 'conv'})
# 문화 점검(12-25)에서 고친 것 — 다시 만들어도 되돌아가지 않게 마지막에 덮는다: 제외 {낱말: 이유} · 고침 {낱말: [새 표기|null, 새 뜻|null]}
fix = json.loads((ROOT / 'data/cliff_culture_fix.json').read_text(encoding='utf-8'))
for r in rows:
    w = r['word']
    if w in fix['제외']: r.update(region='x', why=fix['제외'][w])
    nw, ko = fix['고침'].get(w, (None, None))
    if nw: r['word'] = nw
    if ko: r['ko'] = ko
    if w in fix.get('품사', {}): r['pos'] = fix['품사'][w]
out = {'ends': {name: end for _, name, end in ENDS}, 'keys': {k: name for k, name, _ in ENDS}, 'words': rows}
(ROOT / 'assets/data/cliff').mkdir(exist_ok=True)
(ROOT / 'assets/data/cliff/words_tr.json').write_text(json.dumps(out, ensure_ascii=False, separators=(',', ':')) + '\n', encoding='utf-8')
with CSV.open('w', encoding='utf-8', newline='') as f:
    w = csv.writer(f, lineterminator='\n'); w.writerow(['rank', 'word', 'pos', 'gender', 'ko', 'freq', 'cum_pct', 'region', 'cefr'])
    for r in rows: w.writerow([r['rank'], r['word'], r['pos'], r.get('gender', ''), r['ko'], '', '', r['region'], ''])
from collections import Counter
c = Counter(r['region'] for r in rows)
print('낱말', len(rows), dict(c), '· 접미사', sum(r['pos'] == 'suffix' and r['region'] not in ('x', 'conv') for r in rows), '· 뜻 빈칸', [r['word'] for r in rows if not r['ko'] and r['region'] != 'x'])
print('옛 표에만 있던 말(학습범위 밖이 됨)', len([k for k, o in old.items() if o['region'] != 'conv' and k not in seen]))
