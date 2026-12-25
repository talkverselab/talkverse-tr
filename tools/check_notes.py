"""회화 메모(「표현 = 뜻」)의 표현이 그 줄 대사에 없는 것을 찾는다 — 대사를 고쳐 쓴 뒤 돌릴 것. 어간이 바뀐 꼴(alın → alnına)은 잘못 걸릴 수 있다."""
import json,glob,re
low=lambda s:s.replace('I','ı').replace('İ','i').lower().translate(str.maketrans('âîû','aiu'))
tok=lambda s:re.findall(r"[a-zçğıöşü]+",low(s))
rel=set(json.load(open('assets/data/dialogues/_release.json'))['ids'])
def stem(w):
    w=re.sub(r'(mek|mak)$','',w) if len(w)>4 else w
    return w
IRR={'demek':['de','di'],'yemek':['ye','yi'],'gitmek':['git','gid'],'etmek':['et','ed'],'olmak':['ol']}
def ok(k,toks):
    for w in tok(k):
        c=IRR.get(w,[stem(w)]); 
        if w in toks: continue
        if len(w)<=3 and w not in IRR: 
            if not any(t.startswith(w) for t in toks): return False
            continue
        if any(t.startswith(x[:max(3,len(x)-1)] if len(x)>3 else x) for x in c for t in toks): continue
        return False
    return True
def run():
    out=[]
    for f in sorted(glob.glob('assets/data/dialogues/R*/**/*.json',recursive=True)):
        d=json.load(open(f))
        for t in d['turns']:
            for part in re.split(r'\s+·\s+|\n|;\s|,\s(?=[^=]*=)',t.get('note') or ''):
                if '=' not in part: continue
                k=part.split('=')[0].strip().lstrip('💡').strip()
                if '+' in k or '→' in k or k.startswith('-') or re.search('[가-힣]',k): continue
                if not ok(k,tok(t['tl'])):
                    other=[u['num'] for u in d['turns'] if u is not t and all(x in ' '.join(tok(u['tl'])) for x in tok(k))]
                    out.append((d['id'],t['num'],k,t['tl'],t['note'],other,f))
    return out,rel
if __name__=='__main__':
    o,rel=run(); print(len(o),sum(x[0] in rel for x in o),'다른 줄에 있음',sum(bool(x[5]) for x in o))
    for x in o: print('★' if x[0] in rel else ' ',x[0],x[1],'|',x[3][:70],'|',x[4][:110],'|',x[5])
