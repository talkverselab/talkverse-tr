import json, html, sys
R='/Users/talkverse/talkverse/tr/data/newdlg/TV/'
eps=[json.load(open(R+'tv_%02d.json'%i)) for i in range(1,11)]
src={e['id']:e for e in json.load(open(R+'src_tv.json'))}
E=html.escape
secs=[];nav=[]
for k,d in enumerate(eps,1):
    topic,sub=(d['title'].split(' · ',1)+[''])[:2]
    topic=topic.replace(' 필수 다이얼로그','')
    who={s:('나' if n=='{name}' else n) for s,n in d['speakers'].items()}
    rows=[]
    for t in d['turns']:
        me=d['speakers'][t['speaker']]=='{name}'
        tw=' twist' if t['num']==d['twist'] else ''
        note=f'<p class="note">{E(t["note"])}</p>' if t['note'] else ''
        rows.append(f'<li class="turn {"me" if me else "them"}{tw}"><span class="who">{E(who[t["speaker"]])}</span><div class="bubble"><p class="tl" lang="tr">{E(t["tl"])}</p><p class="ko">{E(t["ko"])}</p>{note}</div></li>')
    state='앱에 있던 편 · 다시 씀' if k<=5 else '새로 쓴 편'
    vs=src[d['id']].get('vs_ko','')
    vsh=f'<div><dt>한국어 편과 견줘 고친 점</dt><dd>{E(vs)}</dd></div>' if vs else ''
    secs.append(f'''<section class="ep" id="tv-{k:02d}" aria-label="{k}편 {E(topic)}">
<div class="inner">
<header><p class="eyebrow"><span class="num">{k:02d}</span><span>{E(d["level"])}</span><span>{len(d["turns"])}줄</span><span class="state">{state}</span></p>
<h2>{E(topic)}</h2><p class="sub">{E(sub)}</p>
<dl><div><dt>고른 까닭</dt><dd>{E(d["why"])}</dd></div><div><dt>장면</dt><dd>{E(d["scene"])}</dd></div><div><dt>익히는 것</dt><dd>{E(d["goal"])}</dd></div>{vsh}</dl></header>
<ol class="chat">{"".join(rows)}</ol>
</div></section>''')
    nav.append(f'<a href="#tv-{k:02d}" data-i="{k-1}"><b>{k:02d}</b>{E(topic)}</a>')
page=open('tpl.html').read().replace('<!--NAV-->',''.join(nav)).replace('<!--EPS-->','\n'.join(secs))
open('index.html','w').write(page); print(len(page))
