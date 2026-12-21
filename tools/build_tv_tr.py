"""토크버스 필수 회화 밑글(data/newdlg/TV/src_tv.json) → 편 파일.

  python3 tools/build_tv_tr.py write     # data/newdlg/TV/tv_XX.json 전부, 공개 편(PUBLISHED)은 assets 에도
  python3 tools/build_tv_tr.py prompt    # 검수용 본문 출력
tv_06~10 은 사용자가 말할 때까지 앱·서버에 넣지 않는다(assets 에 쓰지 않음).
"""
import json, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / 'tools'))
import rd_tr

SER = '토크버스 필수 회화'
PUBLISHED = {'tv_01', 'tv_02', 'tv_03', 'tv_04', 'tv_05'}
SRC = ROOT / 'data/newdlg/TV/src_tv.json'
PURPOSE = {'life': 'survival', 'travel': 'survival', 'work': 'survival'}

out = {}
for e in json.loads(SRC.read_text(encoding='utf-8')):
    d = {'id': e['id'], 'series': SER, 'free': True, 'draft': True,
         'region': 'R1', 'island': e['island'], 'kind': 'short', 'level': e.get('level', 'L1'),
         'title': e['title'], 'emoji': e['emoji'], 'topic': e.get('topic', ''), 'why': e.get('why', ''),
         'scene': e['scene'], 'speakers': e['speakers'], 'register': e['register'], 'twist': e['twist'],
         'twist_type': e['twist_type'], 'purpose': [PURPOSE.get(e['island'], 'making_friends')],
         'domain': [e['island']], 'goal': e['goal'], 'expressions': e['expressions'], 'turns': []}
    for i, t in enumerate(e['turns'], 1):
        d['turns'].append({'num': i, 'speaker': t['speaker'], 'tl': t['tl'], 'rd': rd_tr.rd(t['tl']),
                           'ko': t['ko'], 'note': t.get('note', ''), 'tags': [], 'new': [],
                           'emotion': t.get('emotion', 'neutral')})
    out[e['id']] = d
mode = sys.argv[1] if len(sys.argv) > 1 else 'print'
if mode == 'write':
    for i, d in out.items():
        ps = [ROOT / 'data/newdlg/TV' / f'{i}.json']
        if i in PUBLISHED:
            ps.append(ROOT / 'assets/data/dialogues/R1' / d['island'] / f'{i}.json')
        for p in ps:
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(json.dumps(d, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print('wrote', len(out))
elif mode == 'prompt':
    for k, d in enumerate(out.values(), 1):
        print(f"## {k}편 {d['title']}")
        for t in d['turns']:
            who = '나' if d['speakers'][t['speaker']] == '{name}' else d['speakers'][t['speaker']]
            print(f"{t['num']}. {who}: {t['tl']} ({t['ko']})")
        print()
