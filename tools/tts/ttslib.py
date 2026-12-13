"""회화 음성 공통(터키어): 감정 계획 + 편 JSON → 턴별 남성판·여성판(본문 넷 + 읽을 조각). 일본어앱 tools/tts/ttslib.py 와 같은 구조.
D1 audio_lines 열에 맞춘 이름: text = 터키어 본문, reading = (터키어는 없음, 빈 값), rd = 한글 독음, ko = 한국어 뜻.
모든 턴에 m·f 두 판, 판마다 본문과 mp4 하나. 소리 낼 글이 없는 턴(지문·「……」·스탬프)만 뺀다. 터키어는 성별로 말이 안 바뀌어 두 판의 차이는 이름뿐이다."""
import glob, json, os, re
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
V = json.load(open(f'{R}/data/tts/voices.json', encoding='utf-8'))
EP = {os.path.basename(p)[:-5]: p for p in glob.glob(f'{R}/assets/data/dialogues/*/*/*.json')}
SIL = re.compile(r'[\s…!?.,~♪]|\([^)]*\)|[\U0001F000-\U0001FFFF\u2600-\u27BF\uFE0F]')
BATCHIM = {'이라고', '이라는', '이에요', '이랑', '이야', '으로', '은', '이', '을', '과', '아'}
JOSA = {'이라고': '라고', '이라는': '라는', '이에요': '예요', '이랑': '랑', '이야': '야', '으로': '로', '은': '는', '이': '가', '을': '를', '과': '와', '아': '야',
        '라고': '이라고', '라는': '이라는', '예요': '이에요', '랑': '이랑', '야': '아', '로': '으로', '는': '은', '가': '이', '를': '을', '와': '과'}


def _josa(word, j):
    c = word[-1]
    if not ('가' <= c <= '힣'):
        return j
    has = (ord(c) - 0xAC00) % 28 != 0
    if j in ('으로', '로') and (ord(c) - 0xAC00) % 28 == 8:
        return '로'
    return j if (j in BATCHIM) == has else JOSA.get(j, j)


LANG = 'Turkish'
ENGINE = os.environ.get('TTS_ENGINE', 'moss')   # vox = 문장도 2060 VoxCPM2(참고 음성 복제, 언어 칸 없음) — 12-13 pt 503f922·ar 2042a69 이식


def lang():
    """문장 작업의 언어 칸 — MOSS 는 'Turkish', VoxCPM2(TTS_ENGINE=vox)는 없음."""
    return {} if ENGINE == 'vox' else {'language': LANG}


def spoken(s):
    """음성 모델이 읽을 글: 「…」은 읽게 하지 않는다(늘어짐, DIALOGUE_AUDIO §5). 앞은 지우고 문장 안은 쉼표, 끝은 마침표."""
    s = re.sub(r'^[\s…]+', '', s)
    s = re.sub(r'\s*…+\s*$', '.', s)
    return re.sub(r'\s*…+\s*(?=[?!])', ' ', re.sub(r'\s*…+\s+', ', ', s)).strip()


def merge_short(segs):
    """네 글자 미만 조각은 뒤 조각과 한 조각으로(§5 — 통째로 빠지거나 폭주한다). 감정은 뒤 조각을 따른다."""
    out = []; hold = ''
    for e, x in segs:
        x = (hold + ' ' + x).strip(); hold = ''
        if len(re.sub(r'\W', '', x)) < 4:
            hold = x
        else:
            out.append((e, x))
    if hold and out:
        out[-1] = (out[-1][0], out[-1][1] + ' ' + hold)
    elif hold:
        out.append((segs[-1][0], hold))
    return out


def fills(P, g):
    out = {}
    for k, x in V['fill'].items():
        out[k] = x.get(g) or x
    out.update(P.get('fill', {}))
    return out


def fill(s, F, key):
    """자리 채우기. key = text(터키어) · rd(한글 독음) · ko(한국어 뜻). 한국어 뜻은 이름 뒤 조사를 다시 맞춘다."""
    if '{' not in s:
        return s
    if key == 'ko':
        def rep(m):
            w = (F.get('{' + m.group(1) + '}') or {}).get('ko')
            return m.group(0) if w is None else w + _josa(w, m.group(2))
        s = re.sub(r'\{(\w+)\}(이라고|이라는|이에요|이랑|이야|으로|라고|라는|예요|은|는|이|가|을|를|과|와|아|야|로|랑)(?![가-힣])', rep, s)
    for k, x in F.items():
        s = s.replace(k, x.get(key) or x['text'])
    return s


def turns(ep):
    """[{num, speaker, m:{voice,text,reading,rd,ko,segs:[(감정,읽기)]}, f:{…}, same:bool}] — 소리 없는 턴은 뺀다."""
    P = json.load(open(f'{R}/data/tts/plan/{ep}.json', encoding='utf-8')); d = json.load(open(EP[ep], encoding='utf-8'))
    out = []
    for t in d['turns']:
        T = P['turns'][str(t['num'])]; row = {'num': t['num'], 'speaker': t['speaker']}
        for g in 'mf':
            X = T.get(g) or {}; F = fills(P, g)
            segs = [(s[0], spoken(fill(s[-1], F, 'text'))) for s in (X.get('segs') or T['segs'])]
            segs = merge_short([s for s in segs if SIL.sub('', s[1])])
            row[g] = {'voice': ('am' if g == 'm' else 'af') if t['speaker'] == 'A' else P['cast'][t['speaker']],
                      'text': fill(X.get('text') or t['tl'], F, 'text'), 'reading': '',
                      'rd': fill(X.get('rd') or t.get('rd', ''), F, 'rd'), 'ko': fill(X.get('ko') or t.get('ko', ''), F, 'ko'), 'segs': segs}
        if not row['m']['segs'] or not row['f']['segs']:
            continue
        row['same'] = row['m']['voice'] == row['f']['voice'] and row['m']['segs'] == row['f']['segs']
        out.append(row)
    return out


def seg_files(ep):
    """생성할 조각 [(파일이름, 목소리, 감정, 읽기)] — 두 판이 같으면 c 하나, 다르면 m·f."""
    out = []
    for r in turns(ep):
        for tag in (['c'] if r['same'] else ['m', 'f']):
            x = r['m' if tag == 'c' else tag]
            for i, (emo, text) in enumerate(x['segs']):
                out.append((f"{r['num']:02d}_{i}_{tag}.wav", x['voice'], emo, text))
    return out


def job(ep, name, voice, emo, text, out=None):
    """조각 하나의 PC 작업(MOSS, TTS_ENGINE=vox 면 언어 칸 없이 VoxCPM2)."""
    return {'out': out or f'tr/{ep}/{name}', 'text': text, **lang(), 'reference': f'out/ref_tr/{voice}_{emo}.wav'}


def planned():
    """감정 계획이 있는 편 id(정렬)."""
    return sorted(os.path.basename(p)[:-5] for p in glob.glob(f'{R}/data/tts/plan/*.json') if os.path.basename(p)[:-5] in EP)
