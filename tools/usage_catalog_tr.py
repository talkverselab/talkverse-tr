#!/usr/bin/env python3
"""화면 열람 기록의 화면 목록을 tool/usage_catalog.json 으로 내보낸다(USAGE_LOG.md — 독일어앱 판을 옮김, 2026-12-01).
  python3 tools/usage_catalog_tr.py [빌드 번호]
앱과 같은 기준: 회화 = 공개 편 id(_release.json)와 옛 이야기 L1_<id>, 무료 = 편 파일의 free 표시와 옛 이야기 L1(entitlement.dart freeEpisode) ·
언어감각 = sense/<회 id>, 앞에서 freeSenseLevels 급 무료 · 문법 = grammar/lesson<번호>, 앞에서 freeSteps 개 무료.
내용이나 잠금이 바뀌면 다시 내보내고 uk 세션에 알린다(올리기는 uk)."""
import glob, json, os, re, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
A = f'{R}/assets/data'
J = lambda p: json.load(open(p, encoding='utf-8'))
cur = J(f'{R}/assets/curriculum_tr.json')
rel = set(J(f'{A}/dialogues/_release.json')['ids'])
pages = []
add = lambda page, tier, title: pages.append({'page': page, 'tier': tier, 'title': title})
for f in sorted(glob.glob(f'{A}/dialogues/R[0-4]/*/*.json')):
    e = J(f)
    if e['id'] in rel:
        add(e['id'], 'free' if e.get('free') else 'pro', e.get('title') or e['id'])
for e in J(f'{A}/dialogues/L1.json')['episodes']:
    add(f"L1_{e['id']}", 'free', e.get('title') or e['id'])
for i, lv in enumerate(J(f'{A}/grammar/sense_course.json')['levels']):
    for ls in lv['lessons']:
        add(f"sense/{ls['id']}", 'free' if i < cur['freeSenseLevels'] else 'pro', f"S{lv['id'][1:]} {ls.get('title', '')}".strip())
l0 = J(f'{A}/sentences/tr_l0_sentences.json')['sets'][0]['sentences']
for d in range(1, -(-len(l0) // 20) + 1):
    add(f'l0/day{d}', 'free', f'L0 자주 쓰는 문장 {d}일차')
n = 0
for k, st in enumerate(J(f'{A}/grammar/steps.json')['steps'], 1):
    p = f"{A}/{st.get('file') or 'grammar/lesson%d.json' % st.get('step', k)}"
    if not os.path.exists(p) or not J(p).get('patterns'):
        continue
    add(f"grammar/lesson{J(p).get('lesson', st.get('step', k))}", 'free' if n < cur['freeSteps'] else 'pro', st.get('title') or J(p).get('title', ''))
    n += 1
bad = [p['page'] for p in pages if not re.match(r'^[\w./:#-]{1,120}$', p['page'], re.A)]
assert not bad, bad
assert len({p['page'] for p in pages}) == len(pages), '겹치는 화면 ID'
out = {'build': int(sys.argv[1]), 'pages': pages} if len(sys.argv) > 1 else {'pages': pages}
os.makedirs(f'{R}/tool', exist_ok=True)
json.dump(out, open(f'{R}/tool/usage_catalog.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('화면', len(pages), {t: sum(p['tier'] == t for p in pages) for t in ('free', 'pro')})
