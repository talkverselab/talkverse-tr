#!/usr/bin/env python3
"""역할로만 적힌 조연 이름표에 이름을 붙인다(사용자 지시 2026-12-25). 이름표(speakers)만 바꾸고 대사는 그대로 둔다.

  python3 tools/name_supporting.py          # 무엇이 바뀌는지만
  python3 tools/name_supporting.py --write

성별·나이대는 녹음 배역(data/tts/plan/<편>.json 의 cast)에 맞췄다. 되풀이해 나오는 사람은 편마다 같은 이름.
이름을 붙이지 않는 것: Anons(공항 안내 방송) — 사람 배역이 아님.
"""
import glob, json, re, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
KEEP = {'Anons'}
# 역할 기본 이름(되풀이해 나오는 사람)
BASE = {'Teyze': 'Ayşe Teyze', 'Kapıcı': 'Hüseyin', 'Müdür': 'Nilgün Hanım', 'Bakkal': 'Cemal', 'Çaycı': 'Veli Amca',
        'Hoca': 'Cengiz Hoca', 'Muavin': 'Tolga', 'Eczacı': 'Serpil', 'Ev sahibi': 'Orhan Bey', 'Sekreter': 'Pınar'}
EP = {
 'r0_love_a5': {'Garson': 'Kerem'}, 'r3_love_b6': {'Garson': 'Kerem'},  # 같은 디저트 가게
 'r0_travel_a6': {'Görevli': 'Derya'}, 'r0_travel_b5': {'Görevli': 'Yusuf'},
 'r1_culture_a2': {'Anne': 'Sevgi Hanım'}, 'r3_culture_b5': {'Anne': 'Sevgi Hanım', 'Dede': 'Halil Dede'},  # Zeynep 네
 'r2_friends_b8': {'Baba': 'Kenan Bey'}, 'r1_culture_a5': {'Dede': 'Halil Dede', 'Çocuk': 'Efe'}, 'r3_culture_b3': {'Dede': 'Halil Dede', 'Kahveci': 'İsmail'},
 'r1_culture_a4': {'Teyze': 'Nermin Teyze'}, 'r1_culture_a6': {'Teyze': 'Nermin Teyze'}, 'r1_culture_b6': {'Teyze': 'Nermin Teyze'},  # Zeynep 이모
 'r2_love_b1': {'Anne': 'Nurten Hanım'}, 'r1_culture_c2': {'Teyze': 'Gülay Teyze'}, 'r2_love_b5': {'Teyze': 'Gülay Teyze'},  # Elif 네
 'r3_culture_b1': {'Dede': 'Mehmet Dede', 'Teyze': 'Gülay Teyze'}, 'r3_friends_b3': {'Teyze': 'Emine Teyze'},
 'r1_culture_b1': {'Sunucu': 'Levent'}, 'r1_culture_b3': {'Komşu': 'Rıza Amca'}, 'r1_culture_b4': {'Taksici': 'Selim'},
 'tv_06': {'Simitçi': 'Osman', 'Komşu': 'Selin'}, 'r1_friends_b3': {'Pazarcı': 'Hasan Abi'}, 'r1_life_s11': {'Pazarcı': 'Hasan Abi'},
 'r1_life_a6': {'Komşu': 'Fatma Teyze'}, 'r1_life_b3': {'Yolcu': 'Gamze', 'Şoför': 'Metin'}, 'r1_life_c1': {'Komşu': 'Aysun'},
 'r1_life_s02': {'Fırıncı': 'Yaşar'}, 'r1_life_s03': {'Kasiyer': 'Büşra'}, 'r1_life_s05': {'Komşu': 'Aysun'}, 'r1_life_s07': {'Kurye': 'Onur'},
 'r1_life_s08': {'Kuaför': 'Sibel'}, 'r3_life_s07': {'Kuaför': 'Sibel'}, 'r2_life_b4': {'Kuaför': 'Ceren'}, 'r1_life_s09': {'Garson': 'Volkan'},
 'r1_love_a6': {'Yolcu': 'Kadir'}, 'r1_love_b2': {'Amca': 'Rıza Amca'}, 'r1_study_s03': {'Öğretmen': 'Aylin Hoca'}, 'r1_survival_s1': {'Simitçi': 'Osman'},
 'r1_survival_s2': {'Taksici': 'Metin'}, 'r1_travel_a2': {'Biletçi': 'Sinan', 'Öteki biletçi': 'Uğur'}, 'r1_travel_a3': {'Dondurmacı': 'Mustafa'},
 'r3_love_b1': {'Dondurmacı': 'Mustafa'}, 'r1_travel_a5': {'Keseci': 'Bekir'}, 'r1_travel_b1': {'Satıcı': 'İlhan'},
 'r1_travel_b2': {'Taksici': 'Selim', 'Teyze': 'Hatice Teyze'}, 'r1_travel_b3': {'Resepsiyon': 'Melis'}, 'r1_travel_b4': {'Görevli': 'Derya'},
 'r1_travel_b6': {'Kaptan': 'Orhan Kaptan', 'Teyze': 'Zehra Teyze'}, 'r1_travel_s01': {'Görevli': 'Derya'}, 'r1_travel_s02': {'Taksici': 'Metin'},
 'r1_travel_s03': {'Görevli': 'Esra'}, 'r1_travel_s04': {'Yoldan geçen': 'Bülent'}, 'r1_travel_s05': {'Resepsiyonist': 'Melis'},
 'r1_travel_s06': {'Yolcu': 'İrem'}, 'r1_travel_s07': {'Gişe görevlisi': 'Esra'}, 'r1_travel_s08': {'Satıcı': 'İlhan'},
 'r2_culture_b1': {'Komşu': 'Fatma Teyze'}, 'r2_culture_b2': {'Amca': 'Rıza Amca'}, 'r2_culture_b3': {'Halıcı': 'Kazım'}, 'r3_love_b2': {'Halıcı': 'Kazım'},
 'r2_culture_b4': {'Komşu': 'Fatma Teyze'}, 'r2_culture_b5': {'Falcı': 'Nazlı'}, 'r2_culture_b7': {'Amca': 'Salih Amca', 'Dayı': 'Turgay Dayı', 'Garson': 'Volkan'},
 'r2_culture_b8': {'Baharatçı': 'Nihat'}, 'r2_friends_b3': {'Komşu': 'Fatma Teyze'}, 'r2_life_b3': {'Usta': 'Nuri Usta', 'Kuzen': 'Serdar'},
 'r2_life_s02': {'Usta': 'Nuri Usta'}, 'r3_culture_b6': {'Usta': 'Yakup Usta'}, 'r2_life_b6': {'Komşu': 'Tamer'},
 'r2_life_b7': {'Müşteri hizmetleri': 'Gizem'}, 'r3_life_s03': {'Müşteri temsilcisi': 'Gizem'}, 'r2_life_s01': {'Emlakçı': 'Taner'}, 'r3_life_b6': {'Emlakçı': 'Taner', 'Ev sahibi': 'Şükrü Amca'},
 'r2_life_s03': {'Satıcı': 'Erkan'}, 'r2_life_s05': {'Memur': 'Haluk Bey'}, 'r2_life_s06': {'Komşu': 'Aysun'}, 'r2_life_s07': {'Kurye': 'Onur'},
 'r2_love_b2': {'Komşu': 'Fatma Teyze'}, 'r2_study_b2': {'Oda arkadaşı': 'Merve', 'Yurt görevlisi': 'Adnan'}, 'r3_study_b4': {'Yurt görevlisi': 'Adnan'},
 'r2_study_b5': {'Kimya hocası': 'Tarık Hoca'}, 'r2_study_b6': {'Memur': 'Haluk Bey'}, 'r3_study_b5': {'Memur': 'Haluk Bey'}, 'r3_life_s05': {'Memur': 'Haluk Bey'},
 'r2_travel_b1': {'Kaptan': 'Orhan Kaptan', 'Gelin': 'Damla'}, 'r2_travel_b2': {'Teyze': 'Emine Teyze'}, 'r2_travel_b3': {'Satıcı': 'Ökkeş'},
 'r2_travel_b5': {'Rehber': 'Cihan'}, 'r2_travel_s03': {'Rehber': 'Barış'}, 'r2_travel_b6': {'Amca': 'Salih Amca'}, 'r2_travel_b7': {'Niyetçi': 'Dursun Amca'},
 'r2_travel_b8': {'Balıkçı': 'Temel Amca', 'Çaycı': 'Ramazan'}, 'r2_travel_s01': {'Görevli': 'Derya'}, 'r2_travel_s02': {'Görevli': 'Esra'},
 'r2_travel_s04': {'Garson': 'Volkan'}, 'r2_travel_s05': {'Resepsiyonist': 'Melis'}, 'r2_work_b1': {'İK': 'Sevda Hanım'}, 'r3_work_b1': {'İK': 'Sevda Hanım'},
 'r2_work_b6': {'Müşteri': 'Berna'}, 'r3_work_b2': {'Müşteri': 'Filiz Hanım'}, 'r3_work_b5': {'Müşteri': 'Turgut Bey'},
 'r3_culture_s03': {'Berber': 'Ferhat'}, 'r3_culture_s04': {'Amca': 'Rıza Amca'}, 'r3_life_b2': {'Alıcı': 'Berna Hanım'}, 'r3_life_b3': {'Komşu': 'Aysun'},
 'r3_life_s02': {'Nakliyeci': 'Bekir'}, 'r3_life_s04': {'Doktor': 'Dr. Aslı'}, 'r3_life_s06': {'Satıcı': 'Erkan'}, 'r3_life_s08': {'Komşu': 'Aysun'},
 'r3_love_b3': {'Kahveci': 'İsmail'}, 'r3_study_b1': {'Yolcu': 'Kadir', 'Şoför': 'Metin'}, 'r3_study_b6': {'Gözetmen': 'Aylin Hoca'},
 'r3_travel_b1': {'Taksici': 'Selim', 'Resepsiyon': 'Melis'}, 'r3_travel_b2': {'Satıcı': 'İlhan', 'Turist': 'Sam'},  # 나라 안 정해진 외국인
 'r3_travel_b3': {'Otobüs şoförü': 'Metin', 'Çoban': 'Dursun Amca', 'Kontrolör': 'Sinan'}, 'r3_travel_b4': {'Kaptan': 'Orhan Kaptan', 'Teyze': 'Hatice Teyze', 'Telsiz': 'Yılmaz'},
 'r3_travel_s01': {'Görevli': 'Derya'}, 'r3_travel_s02': {'Yolcu': 'Hatice Teyze'}, 'r3_travel_s03': {'Teyze': 'Emine Teyze'}, 'r3_travel_s04': {'Polis': 'Gökhan'},
 'r3_travel_s06': {'Yolcu': 'Deniz'},  # 대사에서 스스로 말하는 이름
}
HON = {'Teyze', 'Amca', 'Dede', 'Dayı', 'Hoca', 'Usta', 'Kaptan', 'Bey', 'Hanım', 'Abi', 'Dr.'}
NAMED = {'{name}', 'Murat Bey', 'Elif', 'Zeynep', 'Can', 'Emre', 'Deniz', 'Selin', 'Aylin'}


def new_name(ep, v):
    return EP.get(ep, {}).get(v) or BASE.get(v)


def main():
    write = '--write' in sys.argv
    done = {n for m in EP.values() for n in m.values()} | set(BASE.values()) | NAMED
    eps, left, used = set(), [], set()
    pats = ['assets/data/dialogues/R*/*/*.json', 'data/dialogue_new/R*/*/*.json', 'data/newdlg/**/tv_*.json', 'data/newdlg/TV/src_tv.json']
    for p in sorted({q for g in pats for q in glob.glob(str(ROOT / g), recursive=True)}):
        s = open(p, encoding='utf-8').read(); docs = json.loads(s); out = s
        for d in docs if isinstance(docs, list) else [docs]:
            ep, sp = d.get('id'), d.get('speakers')
            if not isinstance(sp, dict): continue
            ch = {}
            for k, v in sp.items():
                if v in done or v in KEEP: continue
                n = new_name(ep, v)
                if n: ch[k] = (v, n)
                else: left.append((ep, v))
            names = [ch[k][1] if k in ch else v for k, v in sp.items()]
            assert len(set(names)) == len(names), (ep, names)
            for k, (v, n) in ch.items():
                pat = re.compile(r'("speakers"\s*:\s*\{(?:"[^"]*"|[^}"])*?"%s"\s*:\s*)"%s"' % (k, re.escape(v)))
                if isinstance(docs, list):
                    i = out.index(f'"{ep}"'); a, b = out[:i], out[i:]
                else: a, b = '', out
                b, c = pat.subn(lambda m: m[1] + json.dumps(n, ensure_ascii=False), b, count=1)
                assert c == 1, (p, k, v)
                out = a + b
            if ch and p.startswith(str(ROOT / 'assets')): eps.add(ep); used |= {(ep, v) for v, _ in ch.values()}
        if out != s:
            a, b = json.loads(s), json.loads(out)
            for x, y in zip(a if isinstance(a, list) else [a], b if isinstance(b, list) else [b]):
                x.pop('speakers', 0); y.pop('speakers', 0); assert x == y, p  # 이름표 말고는 그대로
            if write: open(p, 'w', encoding='utf-8').write(out)
    print('고친 편' if write else '고칠 편', len(eps), '이름 없는 채 남음', left)
    if not write: print('안 쓰인 지정', [(e, r) for e, m in EP.items() for r in m if (e, r) not in used])


if __name__ == '__main__':
    main()
