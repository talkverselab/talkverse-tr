#!/usr/bin/env python3
"""확정한 새 회화(data/dialogue_new/R<n>/<주제>/<id>.json)를 앱 자료에 넣는다 — assets/data/dialogues/R<n>/<주제>/ + 공개 목록 _release.json.
작업 기록 칸(review·written_by)은 빼고 넣는다(앱·서버 원고는 공개 주소로 열린다). 다시 돌려도 같은 결과.
  python3 tools/apply_new_dialogues.py   → 이어서 tools/check_dialogues.py · tools/script_publish.py --publish"""
import glob, json
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
DST = ROOT / 'assets/data/dialogues'
rel_p = DST / '_release.json'
rel = json.loads(rel_p.read_text(encoding='utf-8'))
ids, n = list(rel['ids']), 0
for f in sorted(glob.glob(str(ROOT / 'data/dialogue_new/R[0-9]/*/*.json'))):
    p = Path(f)
    d = {k: v for k, v in json.loads(p.read_text(encoding='utf-8')).items() if k not in ('review', 'written_by')}
    out = DST / p.parts[-3] / p.parts[-2] / p.name
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(d, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    if d['id'] not in ids: ids.append(d['id'])
    n += 1
rel['ids'] = ids
rel_p.write_text(json.dumps(rel, ensure_ascii=False) + '\n', encoding='utf-8')
print(f'새 회화 {n}편 → 앱 자료 · 공개 목록 {len(ids)}편')
