"""tr 낱말 그림 올리기. 기본 = 계획만, --go 면 R2·D1 에 올림. 튀르키예 전용 줄(lang='tr', jp=1)만 넣고 공용 줄은 안 건드린다."""
import json,os,sys,subprocess,time,re
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from PIL import Image
H=Path(__file__).parent;WK=Path.home()/'talkverse-uk/workers/auth';L=lambda f:json.load(open(H/f))
J=L('jobs_tr.json');SEL={s['n']:s for s in L('jobs_sel.json')}
W=L('words_before.json')[0]['results'];I=L('tr_images_before.json')[0]['results'];M={i['word']:i for i in L('manifest_before.json')['items']}
bw={w['word']:w for w in W}
NO={'s0135_allah','s0302_icki','s1209_serefe','e1209','e0610','e0342' if 0 else ''}
DROP={'içki','şerefe','allah'}
redo={}
for f in ('jobs_redo.json','jobs_redo2.json','jobs_redo3.json'):
    if (H/f).exists():
        for r in L(f): redo[r['of']]=r['id']
bad=set((H/'reject.txt').read_text().split()) if (H/'reject.txt').exists() else set()
pick={}
for j in sorted(J,key=lambda j:j['id'][0]!='s'):   # 장면을 새로 쓴 것이 먼저
    if j['id'] in NO: continue
    ws=j.get('words')
    if ws is None: ws=['çirkin'] if j['id']=='s1057_cirkin' else [w for w,_ in SEL[j['n']]['words']]
    f=redo.get(j['id'],j['id'])
    if f in bad: continue
    for w in ws:
        if w not in DROP and w not in pick: pick[w]=f
q=lambda v:"'"+str(v or '').replace("'","''")+"'"
now=time.strftime('%Y-%m-%dT%H:%M:%SZ',time.gmtime());rows=[];ids=[];files=sorted(set(pick.values()))
miss=[f for f in files if not (H/'out'/f'{f}.jpg').exists()]
for w,f in sorted(pick.items()):
    x=bw[w];nm='1225_'+f;i=f'tr/{nm}__'+re.sub(r'[^\w]','_',w);ids.append(i)
    rows.append(f"({q(i)},'tr',0,{q(x['level'])},{q(w)},'',{q(x['ko'])},{q(x['en'])},{q(x['pos'])},'L',{q('tr/1024/'+nm+'.webp')},{q('tr/512/'+nm+'.webp')},0,'local:flux2-klein-4b+region','ok',{q(now)},{q(x['concept'])},1)")
clash=[(i['id'],i['word'],i['rank']) for i in I if i['lang']=='tr' and i['status']=='ok' and i['word'] in pick and i['concept']==bw[i['word']]['concept']]
print('낱말',len(pick),'그림',len(files),'빠진 파일',miss,'같은 낱말의 옛 tr 줄',clash)
assert len(set(ids))==len(ids)
json.dump(pick,open(H/'pick.json','w'),ensure_ascii=False,indent=0)
if '--go' not in sys.argv: sys.exit()
assert not miss
def sh(c):
    r=subprocess.run(c,cwd=WK,capture_output=True,text=True)
    if r.returncode: raise RuntimeError(r.stdout[-400:]+r.stderr[-400:])
    return r.stdout
done=set((H/'r2_done.txt').read_text().split()) if (H/'r2_done.txt').exists() else set()
T=H/'webp';T.mkdir(exist_ok=True)
def put(a):
    f,s,ql=a;k=f'tr/{s}/1225_{f}.webp'
    if k in done: return
    p=T/f'{s}_{f}.webp';Image.open(H/'out'/f'{f}.jpg').convert('RGB').resize((s,s),Image.LANCZOS).save(p,'WEBP',quality=ql)
    for t in range(3):
        try: sh(['npx','wrangler','r2','object','put','talkverse-art/'+k,'--file',str(p),'--content-type','image/webp','--remote']);break
        except Exception:
            if t==2: raise
            time.sleep(5)
    open(H/'r2_done.txt','a').write(k+'\n')
with ThreadPoolExecutor(6) as ex:
    for n,_ in enumerate(ex.map(put,[(f,s,ql) for f in files for s,ql in ((1024,88),(512,86))]),1):
        if n%100==0: print('R2',n,flush=True)
for n in range(0,len(rows),100):
    p=H/'x.sql';p.write_text('INSERT OR REPLACE INTO art_images (id,lang,rank,level,word,reading,ko,en,pos,style,key_1024,key_512,round,dhash,status,created_at,concept,jp) VALUES '+','.join(rows[n:n+100])+';')
    sh(['npx','wrangler','d1','execute','talkverse-db','--remote','--file',str(p)]);print('D1',n+len(rows[n:n+100]),flush=True)
print('DONE')
