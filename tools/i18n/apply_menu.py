#!/usr/bin/env python3
"""공용 화면 문구 번역표를 우리 원고(data/i18n/tr/<코드>.json)에 덮는다.

  python3 tools/i18n/apply_menu.py [표 폴더]      # 기본 ~/talkverse/_shared/menu

원문이 같으면 표의 번역으로 바꾼다(shared 먼저, app/tr 이 우선). 값이 "" 인 것은 지금 번역을 그대로 둔다.
KEEP 의 원문은 이 앱 사정으로 우리 번역을 지킨다. 자리표·한글·줄바꿈이 어긋난 표 값은 쓰지 않고 알린다.
다음: pack_ui.py → script_publish.py --publish
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MENU = Path(sys.argv[1] if len(sys.argv) > 1 else '~/talkverse/_shared/menu').expanduser()
HAN, PH = re.compile('[가-힣]'), re.compile(r'\{\d+\}')
# 「한국어와 비교」 = 「내 언어와 비교」(국기 없음), 「한국어」 칩 = 뜻(학습자 언어) 켜기
KEEP = {'🇰🇷 한국어와 비교', '한국어'}
# 이 앱의 「{0}회」는 회차(몇째 과)인데 표가 「n번」으로 옮긴 언어
KEEP_BY_CODE = {c: {'{0}회'} for c in ('de', 'fil', 'fr', 'it', 'km', 'my', 'nl', 'pt')}

src = json.loads((ROOT / 'data/i18n/ui_src.json').read_text(encoding='utf-8'))
for path in sorted((ROOT / 'data/i18n/tr').glob('*.json')):
    code = path.stem
    table = {}
    for p in (MENU / f'shared/{code}.json', MENU / f'app/tr/{code}.json'):
        if p.exists():
            table.update(json.loads(p.read_text(encoding='utf-8')))
    if not table:
        print(f'{code}: 표 없음')
        continue
    d = json.loads(path.read_text(encoding='utf-8'))
    changed, bad = 0, []
    for kind in ('s', 't'):
        for k in src[kind]:
            v = table.get(k)
            if not v or k in KEEP or k in KEEP_BY_CODE.get(code, ()):
                continue
            if sorted(PH.findall(k)) != sorted(PH.findall(v)) or HAN.search(v) or k.count('\n') != v.count('\n'):
                bad.append((k, v))
                continue
            if d.setdefault(kind, {}).get(k) != v:
                d[kind][k] = v
                changed += 1
    path.write_text(json.dumps(d, ensure_ascii=False, indent=0) + '\n', encoding='utf-8')
    print(f'{code}: 바꿈 {changed} · 못 쓴 표 값 {len(bad)}')
    for k, v in bad[:5]:
        print('   ', repr(k), '→', repr(v))
