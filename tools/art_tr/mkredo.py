import json
J={j['id']:j for j in json.load(open('jobs_tr.json'))}
S={
'e0145':"a young Turkish woman standing by a window holding a folded umbrella and thinking, a round thought bubble above her head showing a small rain cloud",
'e0300':"a curious Turkish boy riding a bicycle for the first time with careful effort, his father running beside him holding the seat",
'e0205':"a determined Turkish woman walking along a long winding path that continues over the hills, footprints behind her",
'e0184':"a young Turkish woman wearing large headphones over her ears, eyes closed, smiling and listening to music, small musical notes floating around her",
'e0295':"a close-up portrait of a smiling Turkish girl pointing at her own cheek with one finger, her face large in the centre",
'e0076':"a Turkish boy shaking his head and holding up one flat palm to refuse a plate of broccoli offered to him, a large red cross mark shape beside him",
'e0264':"a Turkish girl standing right beside a big armchair, with a large soft arrow shape pointing at the side of the armchair",
's0437_hasar':"a small car with a crumpled dented front bumper and a broken headlight, a worried Turkish man looking at the damage",
'e0542':"a large friendly crowd of Turkish people of all ages, men, women, children and grandparents with bare heads, standing close together in a town square and smiling, no flags",
'e0820':"a proud Turkish girl standing on a podium with a gold medal around her neck, one hand on her heart, people clapping beside her, no flags",
'e0999':"a long wooden ruler, a kitchen scale and a measuring cup with water standing side by side on a table",
'e1224':"a Turkish woman politician with uncovered hair in a plain suit speaking at a wooden podium with a microphone, a small audience listening, no flags",
'e1219':"a young Turkish couple holding hands on a bench by the sea at sunset, the man giving the woman a red rose",
'e0447':"a peaceful young Turkish woman with uncovered hair, eyes closed and one hand on her chest, a soft warm glowing light shining from her heart",
'e0663':"a Turkish man holding a box of pastries at the open door of a modern apartment, a smiling Turkish woman with uncovered hair welcoming him in",
'e0572':"a Turkish man turning the hands of a big round alarm clock without numbers to set it",
'e1196':"a Turkish grandmother with uncovered grey hair pouring tea from a two-tier Turkish teapot into small tulip-shaped tea glasses for her granddaughter",
'e1347':"four Turkish people of different ages with bare heads standing together in front of a modern city hall building with steps, each holding a blank identity card, no flags",
'e0896':"a peaceful bright garden above soft white clouds with flowers, a rainbow and a golden sunlight, no people, no buildings",
'e0555':"ancient stone columns and ruins of an old theatre, a Turkish woman guide with uncovered hair showing them to two children",
'e0979':"a kitchen scale with a big heap of red apples on it, a small heap of apples beside it, a Turkish shopkeeper weighing them",
'e0610':"a dark rocky cave with glowing red lava rivers and small flames, no people, no creatures",
'e1073':"one tree divided into four parts showing the four seasons: pink blossoms, green leaves, orange leaves and snow",
'e0884':"a disappointed Turkish woman with a suitcase looking at a large board with one airplane picture crossed out by a big red cross",
'e0715':"a Turkish man in a plain suit standing upright with a warm respectful smile, one hand on his chest, greeting an elderly gentleman",
'e1116':"a polite Turkish boy holding a door open for an elderly woman with uncovered grey hair carrying shopping bags",
'e1230':"a frightened Turkish woman with uncovered hair screaming with her mouth wide open and both hands on her cheeks, a small mouse on the floor",
'e0602':"a Turkish man in front of a tall mirror fixing his collar, his own face and the same clothes reflected in the mirror",
'e1296':"a stylish Turkish woman with uncovered hair in a colourful coat, scarf around her neck and sunglasses walking past a shop window with dressed mannequins",
'e0691':"a clear water spring flowing out from between rocks into a small stream, a Turkish girl filling a cup from it",
'e0522':"a Turkish man stretching a long yellow measuring tape along a wooden table, the tape has only plain lines",
'e1040':"flour, eggs, milk, butter, tomatoes and a mixing bowl arranged on a kitchen counter, ingredients ready for cooking",
'e0830':"a Turkish woman with uncovered hair holding both hands over her heart with a moved gentle smile, small pink hearts floating around her",
'e0417':"seven children with bare heads and visible hair sitting in a circle around one boy in the middle on a round rug, seen from above, no hats, no hoods",
'e0855':"a friendly orange city bus on a street, a driver and four passengers with bare heads and visible hair waving from the windows, no hats, no hoods",
'e0909':"two Turkish friends with bare heads talking to each other on mobile phones from two sides, connected by a dotted line with speech bubbles that are empty",
}
R=[]
for i,(k,t) in enumerate(S.items()):
    R.append({'id':'r'+k,'n':3000+i,'of':k,'words':J[k].get('words') or [],'prompt':f'TVCLAY8 style, {t}. Plain soft pastel background. No text, no letters, no numbers, no writing anywhere; labels and signs are blank.'})
json.dump(R,open('jobs_redo.json','w'),ensure_ascii=False,indent=1);print(len(R))
