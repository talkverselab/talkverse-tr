#!/usr/bin/env python3
"""고친 대사 몇 줄만 다시 녹음(2026-12-25). 편 전체를 다시 만들지 않고 그 턴의 조각만 만들고 그 줄만 바꾼다.
  plan  <줄 json> <작업폴더>            감정 계획의 글을 지금 대사로 맞추고 PC 작업 목록을 만든다(엔진은 그 편의 원래 것: TTS_ENGINE=vox 면 vox 편만, 없으면 MOSS 편만)
  qa    <줄 json> <작업폴더> [--jobs f]  받아쓰기 검사, 나쁜 조각은 다시 만들 목록으로
  pack  <줄 json> <작업폴더> [--upload]  턴 mp4 를 만들고(올리면) R2 에 같은 이름으로, D1 은 그 줄만 UPDATE
줄 json = [{ep, turn, tl}, …]. PC 출력 = out/tr/r1225/<편>/…(생성기가 있는 파일을 건너뛰므로 새 폴더)."""
import datetime, hashlib, json, os, subprocess, sys, tempfile
import ttslib as L
VOX = os.environ.get('TTS_ENGINE') == 'vox'
A = json.load(open(f'{L.R}/data/tts/audio_tr.json', encoding='utf-8'))
cmd, src, W = sys.argv[1:4]; TAG = 'r1225'
NEW = {(r['ep'], r['turn']): r['tl'] for r in json.load(open(src, encoding='utf-8'))}
isvox = lambda ep: any(a.get('engine') == 'vox' for a in A[ep])
T = [(ep, n) for ep, n in NEW if isvox(ep) == VOX]
EPS = sorted({ep for ep, _ in T})


def pieces():
    for ep in EPS:
        for f, v, e, x in L.seg_files(ep):
            if (ep, int(f[:2])) in T:
                yield ep, f, v, e, x


if cmd == 'plan':
    for ep, n in T:
        d = json.load(open(L.EP[ep], encoding='utf-8')); t = [t for t in d['turns'] if t['num'] == n][0]
        assert t['tl'] == NEW[ep, n], (ep, n, t['tl'])
        pf = f'{L.R}/data/tts/plan/{ep}.json'; P = json.load(open(pf, encoding='utf-8')); X = P['turns'][str(n)]
        assert not ({'m', 'f'} & set(X)), (ep, n, '판별 본문 있음')
        if t.get('segs'):
            X['segs'] = [[s[0], s[-1]] for s in t['segs']]
        elif len(X['segs']) == 1:
            X['segs'][0][-1] = t['tl']
        if ''.join(s[-1] for s in X['segs']).replace(' ', '') != t['tl'].replace(' ', ''):
            sys.exit(f'조각이 대사와 다름 {ep} {n} {X["segs"]} / {t["tl"]}')
        json.dump(P, open(pf, 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
    J = [L.job(ep, f, v, e, x, out=f'tr/{TAG}/{ep}/{f}') for ep, f, v, e, x in pieces()]
    n = 'vox' if VOX else 'moss'; json.dump(J, open(f'{W}/job/{n}_jobs.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
    for j in J: print(j['out'], j['reference'].split('/')[-1], j['text'])
elif cmd == 'qa':
    import glob, shutil, qa
    qf = f'{W}/wav/qa.json'; Q = json.load(open(qf)) if os.path.exists(qf) else {}; jobs = []
    for ep, f, v, e, x in pieces():
        k = f'{ep}/{f}'; p = f'{W}/wav/{k}'; q = Q.setdefault(k, {'tries': 0}); q['sim'], q['dur'] = qa.score(p, x) if os.path.exists(p) else (0.0, 0)
        for c in glob.glob(f'{W}/wav/retake/{k[:-4]}.t*.wav'):
            s, d = qa.score(c, x)
            if s > q['sim']: shutil.copy(c, p); q['sim'], q['dur'] = s, d
            os.remove(c)
        q['ok'] = q['sim'] >= qa.PASS; print('OK ' if q['ok'] else 'BAD', k, round(q['sim'], 2), round(q['dur'], 2), x)
        if not q['ok'] and q['tries'] < 3:
            q['tries'] += 1; jobs.append({**L.job(ep, f, v, e, x, out=f"tr/{TAG}/retake/{k[:-4]}.t{q['tries']}.wav"), 'seed': 42 + 97 * q['tries']})
    json.dump(Q, open(qf, 'w'), ensure_ascii=False, indent=0)
    if '--jobs' in sys.argv: json.dump(jobs, open(sys.argv[sys.argv.index('--jobs') + 1], 'w', encoding='utf-8'), ensure_ascii=False, indent=0)
    print('다시 만들 조각', len(jobs))
elif cmd == 'pack':
    import pack
    tmp = tempfile.mkdtemp(); out = f'{W}/mp4'; os.makedirs(out, exist_ok=True); rows = []; q = lambda s: "'" + s.replace("'", "''") + "'"
    for ep in EPS:
        for t in L.turns(ep):
            if (ep, t['num']) not in T: continue
            for g in 'mf':
                x = t[g]; f = f"{out}/{ep}_{t['num']:02d}_{g}.mp4"; d = pack.build(f'{W}/wav', ep, t['num'], 'c' if t['same'] else g, x['segs'], f, tmp)
                rows.append(dict(ep=ep, turn=t['num'], voice=g, speaker=x['voice'], emotion='+'.join(dict.fromkeys(s[0] for s in x['segs'])), key=f"audio/tr/{ep}/{t['num']:02d}_{g}.mp4",
                                 sha1=hashlib.sha1(open(f, 'rb').read()).hexdigest(), ms=int(d * 1000), text=x['text'], rd=x['rd'], ko=x['ko'], f=f))
    for r in rows: print(r['key'], r['ms'], r['text'], '|', r['ko'])
    if '--upload' in sys.argv:
        err = [e for e in map(pack.put, rows) if e]
        if err: sys.exit('R2 실패 ' + ' | '.join(err))
        sf = f'{W}/update.sql'
        open(sf, 'w', encoding='utf-8').write('\n'.join(f"UPDATE audio_lines SET speaker='{r['speaker']}', emotion='{r['emotion']}', ms={r['ms']}, sha1='{r['sha1']}', text={q(r['text'])}, rd={q(r['rd'])}, ko={q(r['ko'])} WHERE lang='tr' AND episode='{r['ep']}' AND turn={r['turn']} AND voice='{r['voice']}';" for r in rows) + '\n')
        x = subprocess.run(pack.W + ['d1', 'execute', 'talkverse-db', '--remote', '--file', sf, '-y'], cwd=L.R, capture_output=True, text=True)
        if x.returncode: sys.exit('D1 실패 ' + x.stderr[-400:])
        for r in rows:
            a = [a for a in A[r['ep']] if a['turn'] == r['turn'] and a['voice'] == r['voice']][0]; a.update({k: r[k] for k in ('speaker', 'emotion', 'sha1', 'ms')})
        json.dump(A, open(f'{L.R}/data/tts/audio_tr.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=0); print('올림', len(rows))
