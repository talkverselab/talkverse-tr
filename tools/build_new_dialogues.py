#!/usr/bin/env python3
"""새 회화 원문(data/dialogue_new/src/*.txt) → 편 JSON(data/dialogue_new/R<n>/<주제>/<id>.json).
앱 자료(assets)·서버 원고에는 넣지 않는다 — 일단 저장만(2026-12-03).
원문 줄: `=== id | kind | register | twist | twist_type | emoji [| 상대 이름]` 뒤에 `화자|터키어|한국어|풀이|감정[|e=표현;d;s]`(d 받아쓰기 · s 심쿵).
제목·주제·상대는 tools/prompts/episodes_tr.md 에서 읽는다. 검사: python3 tools/check_dialogues.py --fix-rd <파일들>"""
import glob, json, re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / 'data/dialogue_new'
EP = {}
for ln in open(ROOT / 'tools/prompts/episodes_tr.md', encoding='utf-8'):
    m = re.match(r'\| (r\d_\w+) \| (\w+) \| (.+?) \| (.+?) \|', ln)
    if m:
        EP[m[1]] = (m[2], m[3], m[4])
PURPOSE = {'life': ['travel', 'study_abroad'], 'travel': ['travel'], 'friends': ['making_friends'], 'love': ['love'],
           'study': ['study_abroad'], 'work': ['work_abroad'], 'culture': ['media', 'travel']}
n = 0
for src in sorted(glob.glob(str(OUT / 'src/*.txt'))):
    cur = None
    eps = []
    for ln in open(src, encoding='utf-8'):
        ln = ln.rstrip('\n')
        if not ln.strip():
            continue
        if ln.startswith('==='):
            h = [x.strip() for x in ln[3:].split('|')]
            cur = {'h': h, 'turns': []}
            eps.append(cur)
        else:
            c = ln.split('|')
            assert len(c) in (5, 6), f'{src}: 칸 수 {len(c)}: {ln}'
            cur['turns'].append(c)
    for e in eps:
        h = e['h']
        id_, kind, reg, tw, twt, emoji = h[:6]
        dom, title, b = EP[id_]
        if len(h) > 6:
            b = h[6]
        region = 'R' + id_[1]
        title = re.sub(r'\((채팅|전화)\)', '', title).strip()
        exprs, turns = [], []
        for i, c in enumerate(e['turns'], 1):
            sp, tl, ko, note, emo = c[:5]
            tags = []
            for t in (c[5].split(';') if len(c) == 6 and c[5] else []):
                if t == 'd':
                    tags.append('dictation')
                elif t == 's':
                    tags.append('simkung')
                elif t.startswith('e='):
                    tags.append('expr:' + t[2:])
                    if t[2:] not in exprs:
                        exprs.append(t[2:])
                else:
                    raise SystemExit(f'{id_}: 모르는 표시 {t}')
            t = {'num': i, 'speaker': sp, 'tl': tl, 'rd': '', 'ko': ko, 'note': note, 'tags': tags, 'new': [], 'emotion': emo}
            if kind == 'chat':
                t['ui'] = 'bubble'
                t['at'] = f'21:{(3 + i * 2):02d}'
            turns.append(t)
        d = {'id': id_, 'region': region, 'island': dom, 'kind': kind, 'draft': True, 'purpose': PURPOSE[dom], 'domain': [dom],
             'title': title, 'emoji': emoji, 'scene': title, 'speakers': {'A': '{name}', 'B': b}, 'register': reg,
             'twist': int(tw), 'twist_type': twt, 'flags': [], 'goal': f'{title} — 핵심 표현 {len(exprs)}개를 소리와 함께 따라 말한다',
             'expressions': exprs, 'review': {'draft': 'claude 2026-12-03'}, 'written_by': 'c', 'turns': turns}
        p = OUT / region / dom / f'{id_}.json'
        p.parent.mkdir(parents=True, exist_ok=True)
        old = json.load(open(p, encoding='utf-8')) if p.exists() else None
        if old:  # 독음은 검사기가 채운 것을 지킨다(대사가 같을 때)
            for t, o in zip(turns, old.get('turns', [])):
                if o.get('tl') == t['tl']:
                    t['rd'] = o.get('rd', '')
        json.dump(d, open(p, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
        n += 1
print(n, '편')
