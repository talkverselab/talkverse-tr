#!/usr/bin/env python3
"""새 회화 원문(src/*.txt)의 줄을 바꾼다 — 구간 낱말을 더 넣을 때 쓴다.
패치 줄: `id|턴|터키어|한국어[|풀이]`. 화자·감정·d·s 표시는 그대로 두고, 새 문장에 없는 핵심 표현 표시(e=)는 뺀다.
쓰기: python3 tools/patch_new_dialogues.py <패치 파일>  → build_new_dialogues.py → check_dialogues.py --fix-rd"""
import glob, re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
low = lambda s: re.sub(r'[^\w ]', ' ', s.replace('I', 'ı').replace('İ', 'i').lower())
P = {}
for ln in open(sys.argv[1], encoding='utf-8'):
    c = ln.rstrip('\n').split('|')
    if len(c) >= 4:
        P[(c[0], int(c[1]))] = c[2:]
done = 0
for f in sorted(glob.glob(str(ROOT / 'data/dialogue_new/src/*.txt'))):
    out, cur, n = [], None, 0
    for ln in open(f, encoding='utf-8').read().split('\n'):
        if ln.startswith('==='):
            cur, n = ln[3:].split('|')[0].strip(), 0
        elif ln.strip():
            n += 1
            if (cur, n) in P:
                c = ln.split('|')
                p = P.pop((cur, n))
                tags = [t for t in (c[5].split(';') if len(c) == 6 and c[5] else [])
                        if not t.startswith('e=') or f' {low(t[2:]).strip()} ' in f' {low(p[0])} '.replace('  ', ' ')]
                c = [c[0], p[0], p[1], p[2] if len(p) > 2 else c[3], c[4]] + ([';'.join(tags)] if tags else [])
                ln = '|'.join(c)
                done += 1
        out.append(ln)
    open(f, 'w', encoding='utf-8').write('\n'.join(out))
print('바꾼 줄', done, '· 못 찾은 패치', list(P))
