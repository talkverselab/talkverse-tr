#!/usr/bin/env python3
"""젬마가 준 변형(data/dialogue_new/para_raw)을 걸러 편 JSON 본문에 넣는다.
본문 tl = 통과한 젬마 문장(첫째), alt = 통과한 둘째, base = Claude 밑글. 줄마다 출처 "src": gemma(젬마 그대로) · gemma+claude(젬마 문장을 Claude 가 고침) · base(쓸 변형이 없어 밑글).
버려질 변형은 되도록 살린다(사용자 12-03): 레벨 밖 낱말·사라진 핵심 표현·구간 낱말은 para_fix.tsv 로 고쳐 확정하고 젬마에 다시 보내지 않는다. 뜻이 달라졌거나 문법이 깨진 것만 para_reject.tsv 로 버린다.
기계 검사(다른 글자·변수·핵심 표현·낱말 수·밑글과 같음) + 사람이 읽고 버린 것(data/dialogue_new/para_reject.tsv: id<TAB>줄<TAB>1|2<TAB>이유)
+ 조금 고친 것(para_fix.tsv: id<TAB>줄<TAB>1|2<TAB>고친 문장).
쓰기: python3 tools/apply_paraphrase.py [--list]   (--list = 걸러진 뒤 남은 후보를 읽기 좋게 찍음, 파일은 안 바꿈)"""
import csv, glob, json, re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
D = ROOT / 'data/dialogue_new'
WORDS = {'R1': (2, 7), 'R2': (3, 10), 'R3': (4, 14)}
OKCH = re.compile(r"^[A-Za-zÇçĞğİıÖöŞşÜüÂâÎîÛû0-9 .,!?…'’\"“”:;\-–—(){}_]+$")
low = lambda s: s.replace('I', 'ı').replace('İ', 'i').lower()
norm = lambda s: re.sub(r'[^\w]', '', low(s))

def load(name):
    p = D / name
    out = {}
    if p.exists():
        for r in csv.reader(open(p, encoding='utf-8'), delimiter='\t'):
            if len(r) >= 4 and not r[0].startswith('#'):
                out[(r[0], r[1], r[2])] = r[3]
    return out
REJ, FIX = load('para_reject.tsv'), load('para_fix.tsv')
listing = '--list' in sys.argv
only = [a for a in sys.argv[1:] if not a.startswith('--')]
stat = {'줄': 0, '변형': 0, '통과': 0, '기계 버림': 0, '읽고 버림': 0, '고침': 0, '밑글 둔 줄': 0, '편': 0}
why = {}
for f in sorted(glob.glob(str(D / 'R[1-3]/*/*.json'))):
    d = json.load(open(f, encoding='utf-8'))
    rp = D / 'para_raw' / f'{d["id"]}.json'
    if not rp.exists() or (only and not any(d['id'].startswith(o) for o in only)):
        continue
    raw = json.load(open(rp, encoding='utf-8'))['para']
    stat['편'] += 1
    lo, hi = WORDS[d['region']]
    last, tw = len(d['turns']), d['twist']
    if listing:
        print(f'\n### {d["id"]} · {d["title"]} · {d["register"]}')
    for t in d['turns']:
        base = t.get('base', t['tl'])
        ex = [x[5:] for x in t.get('tags', []) if x.startswith('expr:')]
        vars_ = sorted(re.findall(r'\{\w+\}', base))
        ok = []
        oksrc = []
        why_l = {}
        stat['줄'] += 1
        cands = [c for c in raw.get(str(t['num']), []) if isinstance(c, str)][:2]
        for k, c in enumerate(cands, 1):
            stat['변형'] += 1
            key = (d['id'], str(t['num']), str(k))
            fixed = key in FIX
            if fixed:
                c = FIX[key]
                stat['고침'] += 1
            c = c.strip()
            n = len(c.split())
            r = None
            if not OKCH.match(c):
                r = '다른 글자'
            elif sorted(re.findall(r'\{\w+\}', c)) != vars_:
                r = '변수 다름'
            elif norm(c) == norm(base):
                r = '밑글과 같음'
            elif any(norm(e) not in norm(c) for e in ex):
                r = '핵심 표현 빠짐'
            elif n > hi or (n < lo and not (d['kind'] == 'chat' or t['num'] in (last, tw) or len(base.split()) < lo)):
                r = '낱말 수'
            elif any(norm(c) == norm(o) for o in ok):
                r = '둘이 같음'
            if r:
                stat['기계 버림'] += 1
                why[r] = why.get(r, 0) + 1
                why_l[k] = r
                continue
            if key in REJ:
                stat['읽고 버림'] += 1
                why_l[k] = '읽고 버림'
                continue
            ok.append(c)
            oksrc.append('gemma+claude' if fixed else 'gemma')
            stat['통과'] += 1
        if listing:
            print(f'{t["num"]} {t["speaker"]} | {base} | {t["ko"]}')
            for k, c in enumerate(cands, 1):
                c2 = FIX.get((d['id'], str(t['num']), str(k)), c)
                print(f'    {k}{"" if c2.strip() in ok else "x(" + why_l.get(k, "?") + ")"} {c2}')
            continue
        t['base'] = base
        if ok:
            t['tl'] = ok[0]
            t['alt'] = ok[1:]
            t['src'] = oksrc[0]
        else:
            t['tl'] = base
            t['alt'] = []
            t['src'] = 'base'
            stat['밑글 둔 줄'] += 1
        t['rd'] = ''
    if not listing:
        d['review']['paraphrase'] = 'gemma 2026-12-03 · claude 검토'
        json.dump(d, open(f, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print(stat, why)
