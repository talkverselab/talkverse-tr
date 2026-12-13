import json, sys
from pathlib import Path
ROOT = Path(__file__).resolve().parent.parent  # 토크버스 필수 회화 5편(12-14) 밑글 → data/newdlg/TV + assets/data/dialogues/R1
sys.path.insert(0, str(ROOT / 'tools'))
import rd_tr

SER = '토크버스 필수 회화'
EP = [
 dict(id='tv_01', island='life', emoji='🔢', title='숫자 필수 다이얼로그 · 전화번호 좀 줘요',
  scene='새로 이사 온 \'나\'에게 옆집 아이셰 아주머니가 뵤렉을 들고 와서 전화번호를 묻는다.',
  goal='숫자 0~10과 전화번호 읽기(세 자리·두 자리씩 묶어 읽음), 112', register='mixed', twist=14, twist_type='reveal',
  purpose=['making_friends'], domain=['life'], expressions=['kaç numara', 'telefon numaran kaç', 'şaka yaptım'],
  speakers={'A': '{name}', 'B': 'Ayşe Teyze'},
  turns=[
  ('B','Hoş geldin komşu! Sana börek getirdim.','어서 와요, 이웃! 뵤렉 가져왔어요.','komşu = 이웃. 튀르키예에서는 새 이웃에게 음식을 가져가는 일이 흔하다.','cheerful'),
  ('A','Çok teşekkür ederim! Siz kaç numarada oturuyorsunuz?','정말 고맙습니다! 아주머니는 몇 호에 사세요?','kaç numara = 몇 번(몇 호)','polite'),
  ('B','Ben yedi numaradayım. Sen sekiz numaradasın, değil mi?','난 7호야. 너는 8호지?','yedi = 7, sekiz = 8','cheerful'),
  ('A','Evet, sekiz numaradayım.','네, 8호에 살아요.','-dayım = ~에 있어요(살아요)','neutral'),
  ('B','Telefon numaran kaç? Bir şey olursa ararım.','전화번호가 몇 번이야? 무슨 일 있으면 전화할게.','telefon numaran kaç = 네 전화번호 몇 번이야','gentle'),
  ('A','Sıfır, beş, üç, iki...','영, 오, 삼, 이…','sıfır = 0, beş = 5, üç = 3, iki = 2','neutral'),
  ('B','Öyle tek tek değil! Beş yüz otuz iki de.','그렇게 한 자리씩 말고! 「오백삼십이」라고 해.','튀르키예 사람은 전화번호를 한 자리씩이 아니라 묶어서 읽는다: 532 = beş yüz otuz iki(오백삼십이).','tsukkomi'),
  ('A','Tamam. Beş yüz otuz iki, dört yüz elli altı, yetmiş sekiz, doksan.','알겠어요. 오백삼십이, 사백오십육, 칠십팔, 구십.','532 456 78 90 — 세 자리, 세 자리, 두 자리, 두 자리로 끊어 읽는다.','neutral'),
  ('B','Aferin! Hemen kaydettim.','잘했어! 바로 저장했어.','Aferin = 잘했어','amused'),
  ('A','Sizin numaranız ne?','아주머니 번호는요?','sizin numaranız ne? = 당신 번호는 뭐예요?(높임)','polite'),
  ('B','Benim numaram çok kolay, yüz on iki.','내 번호는 아주 쉬워. 백십이.','yüz on iki = 112','teasing'),
  ('A','Yüz on iki mi? O ambulans numarası!','112요? 그건 구급차 번호잖아요!','112 = 튀르키예의 긴급 전화(구급·경찰·소방 공통).','surprised'),
  ('B','Şaka yaptım, şaka! Ama numaran bana lazım.','농담이야, 농담! 그런데 네 번호는 나한테 꼭 필요해.','Şaka yaptım = 농담했어 · lazım = 필요해','amused'),
  ('B','Oğlum da bekâr, kızım da bekâr. Hangisi arasın?','우리 아들도 미혼, 딸도 미혼이야. 둘 중 누가 전화하면 좋겠어?','bekâr = 미혼. 동네 아주머니의 중매는 튀르키예 드라마 단골 장면.','teasing'),
 ]),
 dict(id='tv_02', island='friends', emoji='⛴️', title='시간 필수 다이얼로그 · 배는 여섯 시 반',
  scene='이스탄불 선착장. 6시 반 배를 타려고 친구 잔을 기다리며 메시지를 주고받는다.',
  goal='시간 읽기: 정각·buçuk(반)·çeyrek(15분)·geçiyor(지났다)·var(남았다)', register='casual', twist=14, twist_type='reveal',
  purpose=['making_friends'], domain=['travel'], expressions=['saat kaç', 'buçuk', 'çeyrek', 'geçiyor', 'var'],
  speakers={'A': '{name}', 'B': 'Can'},
  turns=[
  ('A','Can, saat kaç, biliyor musun?','잔, 지금 몇 시인지 알아?','Saat kaç? = 몇 시야?','annoyed'),
  ('B','Biliyorum. Saat altı.','알지. 여섯 시.','saat altı = 6시(정각)','neutral'),
  ('A','Hayır! Saat altıyı on geçiyor.','아니거든! 6시 10분이야.','altıyı on geçiyor = 6시를 10분 지났다 = 6시 10분','tsukkomi'),
  ('B','Tamam, tamam. Beş dakikada oradayım.','알았어, 알았어. 5분이면 거기 가.','beş dakikada = 5분 안에','gentle'),
  ('A','Vapur altı buçukta kalkıyor.','배는 6시 반에 떠나.','buçuk = 반 · altı buçukta = 6시 반에. 이스탄불 배는 시간을 정확히 지킨다.','worried'),
  ('B','Biliyorum. Daha yirmi dakika var.','알아. 아직 20분 남았잖아.','var = 있다(남았다)','cheerful'),
  ('A','Can! Saat altıyı çeyrek geçiyor. Neredesin?','잔! 6시 15분이야. 어디야?','çeyrek = 15분(4분의 1) · altıyı çeyrek geçiyor = 6시 15분','annoyed'),
  ('B','Yoldayım. Beş dakika!','가는 중이야. 5분!','Yoldayım = 가는 중이야','neutral'),
  ('A','Altı buçuğa beş var!','6시 반까지 5분 남았어!','altı buçuğa beş var = 6시 반에 5분 전 = 6시 25분','shout'),
  ('B','Koşuyorum işte!','뛰고 있다니까!','işte = (강조) ~라니까','excited'),
  ('A','Saat tam altı buçuk. Vapur kalkıyor!','정확히 6시 반. 배 떠난다!','tam = 정확히','worried'),
  ('B','Neredesin? Seni göremiyorum.','어디야? 안 보여.','','surprised'),
  ('A','Tabii ki vapurdayım! Sen neredesin?','당연히 배 안이지! 넌 어딘데?','Tabii ki = 당연히','tsukkomi'),
  ('B','Ben de vapurdayım! Karşıdan gelen vapura bak. El sallayan benim!','나도 배 안이야! 맞은편에서 오는 배 봐. 손 흔드는 사람이 나야!','karşıdan gelen = 맞은편에서 오는 · el sallamak = 손을 흔들다','excited'),
 ]),
 dict(id='tv_03', island='friends', emoji='🗓️', title='요일 필수 다이얼로그 · 다이어트는 월요일부터',
  scene='빵집 카페. 바클라바를 세 번째 먹는 \'나\'에게 친구 셀린이 다이어트는 언제 하냐고 묻는다.',
  goal='요일 일곱 개: pazartesi·salı·çarşamba·perşembe·cuma·cumartesi·pazar', register='casual', twist=14, twist_type='slip',
  purpose=['making_friends'], domain=['food'], expressions=['pazartesi başlıyorum', 'hafta sonu', 'o zaman'],
  speakers={'A': '{name}', 'B': 'Selin'},
  turns=[
  ('B','Bu ne? Üçüncü baklava bu!','이게 뭐야? 바클라바 세 번째잖아!','üçüncü = 세 번째','tsukkomi'),
  ('A','Merak etme, diyete pazartesi başlıyorum.','걱정 마. 다이어트는 월요일에 시작해.','pazartesi = 월요일. 「월요일부터 시작」은 튀르키예에서도 유명한 농담.','cheerful'),
  ('B','Ama bugün pazartesi!','근데 오늘 월요일이거든!','Ama = 그런데','shout'),
  ('A','O zaman salı olsun, salı daha iyi.','그럼 화요일로 하자, 화요일이 더 좋아.','salı = 화요일 · O zaman = 그럼','neutral'),
  ('B','Salı benim doğum günüm. Pasta var.','화요일은 내 생일이야. 케이크 있어.','doğum günü = 생일','teasing'),
  ('A','Tamam, çarşamba.','좋아, 수요일.','çarşamba = 수요일','neutral'),
  ('B','Çarşamba annem mantı yapacak, sen de geliyorsun.','수요일엔 우리 엄마가 만트 만들어. 너도 오는 거야.','mantı = 튀르키예식 작은 만두','cheerful'),
  ('A','Perşembe?','목요일은?','perşembe = 목요일','worried'),
  ('B','Perşembe akşam kuzenimin düğünü var.','목요일 저녁엔 사촌 결혼식이 있어.','düğün = 결혼식','neutral'),
  ('A','Cuma?','금요일은?','cuma = 금요일','worried'),
  ('B','Cuma ofiste pasta var, Ali\'nin doğum günü.','금요일엔 회사에 케이크가 있어, 알리 생일이야.','','amused'),
  ('A','Cumartesi? Pazar?','토요일? 일요일?','cumartesi = 토요일 · pazar = 일요일','flustered'),
  ('B','Hafta sonu kahvaltı var, pazar kahvaltısı olmadan olmaz!','주말엔 아침 모임이 있지! 일요일 아침 모임은 빠질 수 없어.','hafta sonu = 주말. 튀르키예의 주말 아침 식사(kahvaltı)는 몇 시간씩 이어지는 큰 모임.','excited'),
  ('B','Tamam, ben de pazartesi başlıyorum. Garson, iki baklava daha lütfen!','좋아, 나도 월요일부터 시작할래. 저기요, 바클라바 두 개 더요!','Garson = (식당·카페에서) 저기요, 웨이터','amused'),
 ]),
 dict(id='tv_04', island='life', emoji='🍅', title='돈 필수 다이얼로그 · 흥정은 쉬워요',
  scene='동네 장터(pazar). 튀르키예 돈이 아직 낯선 \'나\'가 채소 장수 하산 아저씨와 흥정한다.',
  goal='돈: lira·kuruş, kaç lira / ne kadar, para üstü(거스름돈), 흥정(pazarlık)', register='mixed', twist=14, twist_type='slip',
  purpose=['survival'], domain=['shopping'], expressions=['kaç lira', 'ne kadar', 'para üstü', 'pazarlık'],
  speakers={'A': '{name}', 'B': 'Hasan Abi'},
  turns=[
  ('B','Buyurun, buyurun! Domates, biber, hepsi taze!','어서 오세요, 어서 와요! 토마토, 고추, 다 싱싱해요!','Buyurun = 어서 오세요 / 여기 있어요','cheerful'),
  ('A','Domatesin kilosu ne kadar?','토마토 1킬로에 얼마예요?','ne kadar = 얼마 · lira = 튀르키예 돈, 1 lira = 100 kuruş','polite'),
  ('B','Altmış lira.','60리라요.','altmış = 60','neutral'),
  ('A','Altmış lira mı? Çok pahalı!','60리라요? 너무 비싸요!','pahalı = 비싼','surprised'),
  ('B','Pahalı mı? Bu gerçek köy domatesi!','비싸다고요? 이거 시골 토마토예요!','köy = 시골, 마을','tsukkomi'),
  ('A','Pazarlık yapalım, yetmiş lira olur mu?','흥정해요, 70리라 어때요?','pazarlık = 흥정 · yetmiş = 70 · olur mu? = 돼요?','teasing'),
  ('B','Yetmiş mi? ...Olur, olur! Tabii olur!','70이요? …되죠, 되죠! 물론 되죠!','','surprised'),
  ('A','Bir kilo verin lütfen. Buyurun, yüz lira.','1킬로 주세요. 여기 100리라요.','yüz = 100','polite'),
  ('B','Otuz lira para üstünüz. Elmalara da bakın!','거스름돈 30리라요. 사과도 보세요!','para üstü = 거스름돈','cheerful'),
  ('A','Elmalar ne kadar?','사과는 얼마예요?','ne kadar = 얼마','neutral'),
  ('B','Elmanın kilosu elli lira ama size elli beş!','사과는 1킬로 50리라인데 손님한텐 55!','elli = 50, elli beş = 55','teasing'),
  ('A','Elli beş mi? Bu nasıl indirim?','55요? 이게 무슨 할인이에요?','indirim = 할인','surprised'),
  ('B','Size özel indirim! Sadece sizin için.','손님 특별 할인! 손님한테만.','özel = 특별한','amused'),
  ('A','Pazarlık çok kolaymış, altmış liralık domatesi yetmiş liraya aldım!','흥정 정말 쉽네요, 60리라짜리 토마토를 70리라에 샀어요!','altmış liralık = 60리라짜리','excited'),
 ]),
 dict(id='tv_05', island='life', emoji='🏢', title='큰 숫자 필수 다이얼로그 · 바다가 보이는 집',
  scene='이스탄불 부동산. 방을 구하러 온 \'나\'와 중개인 무라트 씨.',
  goal='큰 숫자: bin(천)·on bin·yüz bin·milyon, 월세(kira)·보증금(depozito)·중개 수수료(komisyon)', register='polite', twist=14, twist_type='reveal',
  purpose=['survival'], domain=['life'], expressions=['kirası ne kadar', 'bin', 'milyon', 'toplam'],
  speakers={'A': '{name}', 'B': 'Murat Bey'},
  turns=[
  ('B','Hoş geldiniz! Bu daire çok güzel, hem de deniz manzaralı!','어서 오세요! 이 집 정말 좋아요. 바다가 보여요!','daire = 아파트 한 채 · deniz manzaralı = 바다 전망','cheerful'),
  ('A','Kirası ne kadar?','월세가 얼마예요?','kira = 월세','polite'),
  ('B','Aylığı kırk beş bin lira.','한 달에 4만 5천 리라요.','bin = 천(1,000) · kırk beş bin = 45,000 · aylığı = 한 달치','neutral'),
  ('A','Kırk beş bin mi? Çok pahalı!','4만 5천이요? 너무 비싸요!','','surprised'),
  ('B','İstanbul\'da normal. Depozito iki kira, yani doksan bin lira.','이스탄불에선 보통이에요. 보증금은 월세 두 달치, 그러니까 9만 리라.','depozito = 보증금 · doksan bin = 90,000','polite'),
  ('A','Doksan bin...','9만…','','worried'),
  ('B','Bir de komisyon var, bir kira. Toplam yüz otuz beş bin lira.','중개 수수료도 있어요, 월세 한 달치. 합계 13만 5천 리라.','komisyon = 중개 수수료 · yüz otuz beş bin = 135,000 · toplam = 합계','polite'),
  ('A','Yüz otuz beş bin! Peki satın almak istesem kaç lira?','13만 5천! 그럼 사려면 몇 리라예요?','satın almak = 사다 · istesem = 원한다면','shout'),
  ('B','Satılık fiyatı on iki milyon lira.','매매가는 1,200만 리라예요.','milyon = 백만 · on iki milyon = 12,000,000','neutral'),
  ('A','On iki milyon mu! Ben bunu ancak yüz yılda öderim.','1,200만! 나는 백 년은 걸려야 갚겠네요.','yüz yıl = 백 년','sad'),
  ('B','Merak etmeyin, size daha ucuz bir daire göstereyim. Ayda on bin lira.','걱정 마세요, 더 싼 집 보여 드릴게요. 한 달에 1만 리라.','on bin = 10,000','gentle'),
  ('A','On bin mi? Deniz manzarası var mı?','1만이요? 바다 보여요?','','excited'),
  ('B','Tabii, bodrum katta ama deniz manzarası var.','물론이죠! 지하층이지만 바다가 보여요.','bodrum kat = 지하층','teasing'),
  ('A','Bu deniz manzarası değil, duvardaki deniz fotoğrafı!','이건 바다 전망이 아니라 벽에 붙은 바다 사진이잖아요!','duvar = 벽 · fotoğraf = 사진','tsukkomi'),
 ]),
]

out = {}
for e in EP:
    d = {'id': e['id'], 'series': SER, 'free': True, 'draft': True,
         'region': 'R1', 'island': e['island'], 'kind': 'short', 'title': e['title'], 'emoji': e['emoji'],
         'scene': e['scene'], 'speakers': e['speakers'], 'register': e['register'], 'twist': e['twist'],
         'twist_type': e['twist_type'], 'purpose': e['purpose'], 'domain': e['domain'], 'goal': e['goal'],
         'expressions': e['expressions'], 'turns': []}
    for i, (sp, tl, ko, note, emo) in enumerate(e['turns'], 1):
        d['turns'].append({'num': i, 'speaker': sp, 'tl': tl, 'rd': rd_tr.rd(tl), 'ko': ko, 'note': note,
                           'tags': [], 'new': [], 'emotion': emo})
    out[e['id']] = d
mode = sys.argv[1] if len(sys.argv) > 1 else 'print'
if mode == 'write':
    for i, d in out.items():
        for p in (ROOT / 'data/newdlg/TV' / f'{i}.json', ROOT / 'assets/data/dialogues/R1' / d['island'] / f'{i}.json'):
            p.parent.mkdir(parents=True, exist_ok=True)
            p.write_text(json.dumps(d, ensure_ascii=False, indent=1) + '\n', encoding='utf-8')
    print('wrote', len(out))
elif mode == 'prompt':
    for k, d in enumerate(out.values(), 1):
        print(f"## {k}편 {d['title']}")
        for t in d['turns']:
            who = '나' if d['speakers'][t['speaker']] == '{name}' else d['speakers'][t['speaker']]
            print(f"{t['num']}. {who}: {t['tl']} ({t['ko']})")
        print()
