#!/usr/bin/env python3
"""새 회화 한 편씩 로컬 LLM(젬마)에 보내 줄마다 바꿔 말한 문장 2개를 받는다.
주소는 환경변수 GEMMA_URL(…/api/chat). 한 번에 한 편만(다른 세션과 한 줄로 선다), 제한 30분, 실패하면 5분 뒤 다시(3번까지).
받은 그대로 data/dialogue_new/para_raw/<id>.json 에 둔다 — 검토는 따로(para/ 에 통과한 것만).
쓰기: GEMMA_URL=http://…/api/chat python3 tools/paraphrase_gemma.py [id …]   (이미 받은 편은 건너뜀)"""
import glob, json, os, sys, time, urllib.request
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent
D = ROOT / 'data/dialogue_new'
URL = os.environ['GEMMA_URL']
MODEL = os.environ.get('GEMMA_MODEL', 'gemma4:31b-it-qat')
REG = {'polite': 'kibar (siz)', 'casual': 'samimi (sen)', 'chat': 'mesajlaşma dili (sen)', 'mixed': 'karışık — her satırın kendi hitabını (siz/sen) koru'}
LV = {'R1': 'A1 (çok kolay kelimeler, en fazla 7 kelime)', 'R2': 'A2 (kolay kelimeler, en fazla 10 kelime)', 'R3': 'B1 (en fazla 14 kelime)'}

def ask(d):
    def keep(t):
        ex = [x[5:] for x in t.get('tags', []) if x.startswith('expr:')]
        return f'   [şu ifade aynen kalsın: {", ".join(ex)}]' if ex else ''
    lines = '\n'.join(f'{t["num"]}. [{t["speaker"]}] {t["tl"]}   (anlam: {t["ko"]}){keep(t)}' for t in d['turns'])
    prompt = f"""Sen İstanbullu, 20'li yaşlarda bir yazarsın. Aşağıda Türkçe öğrenenler için kısa bir günlük konuşma var.
Sahne: {d['scene']} · Hitap: {REG[d['register']]} · Seviye: {LV[d['region']]}

Her satır için, AYNI anlamı taşıyan 2 farklı doğal söyleyiş yaz (paraphrase).
Kurallar:
- Anlam, hitap (siz/sen) ve seviye aynı kalsın. Uzunluk yakın olsun.
- Günlük konuşma dili; kitap dili yok. Dil bilgisi doğru olsun.
- Yalnızca Türkçe yaz. {{name}} ve {{lang}} gibi değişkenleri aynen bırak.
- Orijinal cümleyi aynen tekrar etme.
- Köşeli parantezde "aynen kalsın" denen ifadeyi iki söyleyişte de kelimesi kelimesine kullan; cümlenin geri kalanını değiştir.
- Çok kısa satırlarda (1-2 kelime) da iki farklı, doğal seçenek ver.
- Yalnızca JSON döndür: {{"1": ["...", "..."], "2": ["...", "..."], ...}} — her satır numarası için tam 2 cümle.

Konuşma:
{lines}"""
    body = {'model': MODEL, 'stream': False, 'think': False, 'format': 'json', 'options': {'temperature': 0.7, 'num_ctx': 4096},
            'messages': [{'role': 'user', 'content': prompt}]}
    req = urllib.request.Request(URL, json.dumps(body).encode(), {'Content-Type': 'application/json'})
    r = json.load(urllib.request.urlopen(req, timeout=1800))
    out = json.loads(r['message']['content'])
    assert all(isinstance(out.get(str(t['num'])), list) for t in d['turns']), '줄 번호가 모자람'
    return out

files = sorted(glob.glob(str(D / 'R[1-3]/*/*.json')))
want = set(sys.argv[1:])
(D / 'para_raw').mkdir(exist_ok=True)
for f in files:
    d = json.load(open(f, encoding='utf-8'))
    if want and d['id'] not in want:
        continue
    o = D / 'para_raw' / f'{d["id"]}.json'
    if o.exists():
        continue
    if (D / 'STOP').exists():  # 차례가 끝났거나 멈추라는 말을 들으면 이 파일을 만든다(보낸 한 편은 받고 멈춤)
        print('STOP 파일이 있어 멈춤', flush=True)
        break
    for k in range(3):
        t0 = time.time()
        try:
            out = ask(d)
            json.dump({'id': d['id'], 'model': MODEL, 'src': {str(t['num']): t['tl'] for t in d['turns']}, 'para': out},
                      open(o, 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
            print(time.strftime('%H:%M:%S'), d['id'], 'ok', round(time.time() - t0), 's', flush=True)
            break
        except Exception as e:
            print(time.strftime('%H:%M:%S'), d['id'], '실패', repr(e)[:200], flush=True)
            time.sleep(300)
