"""낱말 그림 튀르키예판 작업 목록(사용자 2026-12-25: 「300장 다고쳐」「그림은 우리로컬모델써」). jobs_sel.json → jobs_tr.json"""
import json, sys, hashlib
sel = json.load(open(sys.argv[1]))
# 장면을 새로 쓰는 것: (이름, 번호, 낱말들, 장면). 같은 그림을 쓰던 낱말 가운데 적힌 낱말에만 붙는다.
S = [
 ('okay', 86, ['tamam'], 'a cheerful Turkish boy nodding with a big smile, a large green check mark shape floating beside him, both hands relaxed at his sides'),
 ('allah', 135, ['allah'], 'only a pair of open hands side by side, palms facing up, seen from behind, warm golden light falling softly from above, calm sky background, no face, no person, no statue'),
 ('tanri', 135, ['tanrı'], 'bright golden sun rays breaking through big soft white clouds in a pale blue sky, no people, no statue, no building'),
 ('icki', 302, ['içki'], 'a plain dark bottle with a blank label and two small empty glasses on a wooden table, no people'),
 ('serefe', 1209, ['şerefe'], 'close-up of two hands clinking two glasses together above a dinner table, small sparkles at the point of contact, only hands and glasses visible'),
 ('zavalli', 637, ['zavallı'], 'a small wet grey kitten sitting alone in the rain under a broken umbrella, looking sad'),
 ('aclik', 1271, ['açlık'], 'a Turkish teenage boy sitting at a table in front of an empty plate with a fork in his hand, holding his stomach'),
 ('kole', 1149, ['köle'], 'a heavy broken iron chain and an open iron shackle lying on the ground, one link snapped apart, no people'),
 ('cehennem', 610, ['cehennem'], 'a dark rocky cave filled with big orange and red flames and glowing lava, no people'),
 ('aptal', 281, None, 'a silly Turkish man wearing two different shoes and a cooking pot on his head, scratching his head in confusion'),
 ('nefret', 369, None, 'two Turkish men standing back to back with crossed arms and angry frowning faces, a jagged crack in the ground between them'),
 ('amca', 616, None, 'a friendly middle-aged Turkish man with a moustache holding the hand of his little nephew, both smiling, the man much taller than the boy'),
 ('baskan', 385, None, 'a Turkish politician in a suit speaking at a podium with a blank front, a mixed audience of men and women with uncovered hair listening, seen from behind'),
 ('guc', 289, None, 'a strong Turkish woman with a dark ponytail lifting a heavy barbell above her head, proud smile'),
 ('istek', 764, None, 'a Turkish girl politely holding out one open hand toward a cookie jar held by her grandmother with short grey hair'),
 ('dilek', 213, None, 'a Turkish girl with closed eyes about to blow out one candle on a small cake, making a wish'),
 ('bati', 936, None, 'a big orange sun setting on the horizon over the sea, a round compass without letters in front, its red needle pointing left toward the sun'),
 ('afrika', 1290, None, 'a giraffe and an elephant standing beside an acacia tree on a golden savanna, no people'),
 ('dava', 387, None, 'a wooden judge gavel and golden balance scales on a desk in a courtroom, no people'),
 ('hasar', 437, None, 'a car with a dented door and a cracked window parked on a street, no people'),
 ('cesit', 824, ['çeşit'], 'one wooden tray with many different kinds of fruit neatly sorted in small separate boxes, no people'),
 ('deneme', 789, None, 'a Turkish boy trying to ride a bicycle for the first time, wobbling, his father running behind with open arms'),
 ('kat', 501, None, 'a tall simple apartment building with five clearly separated floors, one floor highlighted in warm yellow light'),
 ('ozgur', 775, ['özgür', 'serbest'], 'a small bird flying out of an open birdcage into a wide blue sky'),
 ('kovmak', 342, ['kovmak'], 'an annoyed Turkish shopkeeper pointing firmly to the open door while a mischievous boy walks out'),
 ('kemer_muz', 1057, None, 'a funny ugly knitted sweater with clashing colours and crooked pom-poms on a hanger, no people'),
]
S[-1] = ('cirkin',) + S[-1][1:]
full = {s[1] for s in S if s[2] is None}
h = lambda k, m: int(hashlib.md5(k.encode()).hexdigest(), 16) // 7 % m
def who(k):
    hair = ['wavy dark brown', 'straight black', 'curly brown', 'light brown', 'shoulder-length auburn'][h(k, 5)]
    face = ['a clean-shaven face', 'a short beard', 'a moustache', 'light stubble'][h(k + 'm', 4)]
    return {'man': f'a Turkish man with short dark hair and {face}', 'woman': f'a Turkish woman with {hair} hair, her hair fully visible and uncovered',
            'boy': 'a Turkish boy with short brown hair', 'girl': f'a Turkish girl with {hair} hair', 'baby': 'a Turkish baby',
            'old man': 'an elderly Turkish man with grey hair and a grey moustache', 'old woman': 'an elderly Turkish woman with short grey hair, her hair uncovered'}
KEEP = ' Light olive skin. Everyone wears plain modern everyday clothes: no headscarves, no hats, no kimono, no turbans. Keep the same number of people, the same poses, expressions, objects and background. Do not add anyone.'
E = []
for j in sel:
    if j['n'] in full: continue
    M = who(j['k']); t = j['tags']
    if 'crowd' in t: p = 'Change only the people: every person becomes Turkish with dark or brown hair; every woman has her hair uncovered. Keep each person\'s gender and age.'
    else:
        c = {}
        for x in t: c[x] = c.get(x, 0) + 1
        p = 'Change only the people: ' + '; '.join((f'the {x} becomes {M[x]}' if n == 1 else f'each {x} becomes {M[x]}') for x, n in c.items() if x in M) + '.'
    E.append({'id': f"e{j['n']:04d}", 'n': j['n'], 'src': j['k'], 'prompt': p + KEEP, 'words': [w for w, _ in j['words']]})
T = [{'id': f's{n:04d}_{a}', 'n': n, 'prompt': 'TVCLAY8 style, ' + p + '. Plain soft pastel background. No text, no letters, no writing anywhere; labels and signs are blank.', 'words': w} for a, n, w, p in S]
json.dump(T + E, open(sys.argv[2], 'w'), ensure_ascii=False, indent=0); print(len(T), len(E))
