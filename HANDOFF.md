# HANDOFF — talkverse-tr (터키어 앱) · 2026-11-09

- **12-29 유료 문장 구멍(uk, 다음 빌드부터)** — 문장 카드·말하기·청크 검색의 회화 문장은 12-13 부터 이미 잠겨 있었음. 고친 것: 청크 검색에 잠긴 문법 스텝 예문이 들어가던 것(지금은 문법이 한 스텝이라 나온 적 없음), 이용권이 바뀌면 검색 목록을 다시 모음, 회화 첫 카드에 잠긴 편의 첫 대사가 나오던 것(`Entitlement.cardDialogue`), 세 화면의 듣기는 녹음 먼저(`services/turn_lines.dart` speakRow). 시험 `test/turn_lock_test.dart`. 이어서 고침: 접사 화면 예문도 열린 편만(`AffixExample.open`, 예문이 없으면 설명만), 문장 카드·말하기·찾기·옛 이야기·접사 예문의 `{name}` 자리를 회화 화면처럼 채움(`TurnShown`).
- **기다리는 답(12-29)** — 단어장에 없는 낱말·표현 132개(`data/review/write/missing_lemmas.csv`)를 「회화 단어」로 더하고 21개 언어로 번역할지. 빌드 75 는 지시가 있을 때만(기본형 넣기 먼저, 아래 줄). 통합 앱 상품 답은 `READY/asc_products/{tr,kk,uz}.md` 로 uk 에 전함.
- **12-27 이 세션이 tr·kk·uz 세 앱을 맡음** — kk f6f314f·uz daac3f3 인계 끝, 두 폴더도 여기서 고침. 앱은 셋 그대로. **사용자가 고른 것(12-27, 고르는 창)**: ① 코드는 앱마다 따로 두고 **고친 것만 서로 옮긴다**(한 벌로 합치지 않음) ② 단어 퀴즈에서 뜻이 일부 겹치는 낱말은 보기에서 뺀다 ③ 회화 1,982줄 낱말 기본형 넣기 **지금 시작**(11-25 멈춤 풀림). 견준 내용은 세 저장소의 `MERGE_ANSWERS.md`.
- **12-27 회화 낱말 기본형 1,982줄 준비 끝(아직 앱·서버에 안 넣음)** — 도구가 단 것을 줄마다 검토(AI, 원어민 아님)해 낱말 7,686개를 `data/lemmas_tr.json` 에 모음. **⚠ 빌드 75 를 만들 때 먼저 `python3 tools/apply_lemmas.py` → 시험 → 빌드 → 빌드가 나간 뒤 `script_publish.py --publish`.** 깔린 74 는 그림을 순위로도 찾아 먼저 올리면 엉뚱한 그림이 붙음. 넣어 본 상태로 시험 126개 통과. 대사를 고치면 그 줄은 `--check` 에 「다시 볼 줄」로 나옴. `add_lemmas.py --all` 은 쓰지 말 것(검토 안 된 것으로 덮음). 단어장에 없어 눌러도 뜻이 안 나오는 낱말·표현 132개 = `data/review/write/missing_lemmas.csv`(더할지는 사용자 결정).
- **지금 기다리는 것(12-26, lab 계정으로 옮긴 뒤)**: ① (답 받음, 위 줄) ② PC 작업 재개 뒤 빌드 74 APK(Zealot 서버에서 꺼냄, 아래 12-25 17:10 줄)·`READY/tr_resume_1225/tr-ios.ipa` 를 PC `D:\OneDrive\app project\turkish_universe\`(IPA 는 `ios\`)에 백업 ③ 다음 빌드(75 부터, 사용자 지시 뒤에만 — 위 기본형 넣기 먼저)가 나간 다음 회화 대사 8줄 모자 철자.
- **12-26 회화 그림이 대사를 앞서지 않게(uk CUT_SPLIT, 다음 빌드부터)** — 두 줄에 한 컷 대신 컷을 편 전체에 고르게 나눔(`ArtService.cutNo`). 지금 그림이 있는 14편은 7~8줄·4컷이라 보이는 것은 그대로, 앞으로 들어올 긴 편부터 다름.
- **12-26 단어장에서 2개 뺌(uk WORDFIX3, 사용자 「모두 고치기」)** — yumak(드문 낱말, 분석이 잘못 묶인 것으로 보임)·na(무례하게 들릴 수 있음). 제외 98개, 서버 rev 48, 옛 파일 사본 `READY/tr_resume_1225/server_before_1226f/`. 번역 묶음은 안 올림(두 낱말 뜻만 빠지는 차이라 다음에 올릴 때 함께). sağ ol 은 앱에서 이미 「thanks」 라 그대로.
- **12-26 회화 메모·뜻으로 찾기(uk WORDCHECK2 마~차)** — 서버 rev 47, 옛 파일 사본 `READY/tr_resume_1225/server_before_1226e/`.
  - 메모(「표현 = 뜻」): 대사를 고쳐 쓴 뒤 옛 표현이 남은 193줄(97편) 고침 — 뜻이 지금 대사에 맞으면 표현만 바꾸고(21개 언어 번역도), 안 맞으면 메모를 뺌. 다시 셀 때 `python3 tools/check_notes.py`(남은 17개는 alın → alnına 처럼 어간이 바뀐 것이라 맞음).
  - 「💡 메모」는 틀보다 먼저 표시를 떼고 찾음(다음 빌드). 메모 전부를 실제 tr() 로 돌리는 시험 `test/memo_lead_test.dart` — 고치기 전에도 깨진 것은 없었고 「… için」 하나만 다른 메모 번역을 가져왔음(뜻은 맞음).
  - 단어장·청크 검색이 화면에 보이는 뜻(고른 화면 언어)에서도 찾음 — 다음 빌드부터, 기기 화면으로는 안 봄.
- **12-25 켤 때 첫 화면을 바로 그림(다음 빌드에 들어감, 빌드는 사용자 지시 뒤)** — `StartingScreen` 을 먼저 그리고 자료 넣기·서버 원고(3초까지)·그림 목록(6초까지)은 뒤에서 함께(`embed.dart` `_startupWork`). 통합 앱 방식 시험 `test/startup_test.dart`. 기기에서 시간을 재 보지 않았으니 빌드 뒤 새로 설치해 확인할 것.
- **12-25 18:02 아이폰 TestFlight 2612251759 올림** — 안드로이드 74 와 같은 앱 코드(`c450227`), 심사 제출 없음. IPA 사본 `READY/tr_resume_1225/tr-ios.ipa`, PC 백업은 아직(PC 재개 뒤). `IOS_PC=none bash tools/ios_release.sh` 면 PC 백업을 건너뜀.
- **12-25 필수 회화 1편 전화번호**: 끝 두 자리를 말하지 않게 10·11번 줄 고침(`c0c28c5`, 서버 rev 40). 이 편은 녹음 없음.
- **12-25 17:10 빌드 74 끝** — 커밋 `c450227`, 안드로이드 APK, Zealot 설치 `apps.talkverse.uk/7cKdr/1539`. 다음 빌드 번호는 75 부터. PC 백업(scp)은 아직 — READY 사본은 12-29 정리 때 지움(해시가 같은 Zealot 서버 파일 확인: 컨테이너 `zealot-zealot-1` 의 `/app/public/uploads/apps/a30/r1539/binary/app-release.apk`, SHA-256 e7187656…) — PC 백업은 이 파일을 꺼내서. 아이폰은 uk 가 알리면.
- **12-26 이상한 단어·엉뚱한 뜻 오류(uk `WORDCHECK2_20261226.md`)** — 서버 rev 46, 옛 파일 사본 `READY/tr_resume_1225/server_before_1226d/`.
  - 철자: 모자 빠진 13개(hikâye imkân dükkân kâğıt mahkûm rüzgâr şikâyet zekâ hâkim mekân kâbus bekâr inkâr) 고침 — 목록에는 2개뿐이었으나 같은 잘못이라 함께. 그림표는 이미 바른 철자라 그림도 다시 붙음(bekâr·hâkim 줄만 더함). bağ 는 앱에서 「bond / tie」로 맞게 나와 그대로 둠. 외움 표시는 `_renamed` 가 다음 빌드부터 이어 줌.
  - **낱말 뜻은 `UiLang.trWord(뜻, 낱말)` 로만 그릴 것** — 주제별 단어 목록·카드 3곳이 화면 문구 번역을 써서 Evet(네)가 「your」로 나왔음. 코드는 다음 빌드부터(`VocabWord.mean`), 깔린 앱은 화면 문구 「네」 번역을 21개 언어에서 「Yes」 쪽으로 바꿔 바로 고침. 낱말 칩의 짧은 뜻도 같은 방식으로. 시험 `test/word_meaning_test.dart`.
  - 칩: 기본형이 있는 회화는 옛 이야기 5편(L1.json 40줄)뿐, 2곳 고침(Sağ ol → sağ ol, Tabii → tabii). 두 번 번역·읽기만 같은 낱말 잇기는 없음.
  - ⚠ 회화 대사에는 모자 없는 철자가 8줄 남음(r1_culture_b2 Bekar · r1_life_a6 rüzgar · r2_travel_b7 kağıt · r2_culture_b3·r3_love_b2·r3_travel_b2 dükkan · r3_culture_b1 hikaye). 대사를 바꾸면 녹음 글과 달라져 그 편 전체가 기기 음성으로 바뀌므로, 모자를 무시하는 `DialogueAudio.sameText`(이번에 넣음)가 든 빌드가 나간 뒤에 고칠 것.
- **12-26 낱말 뜻을 화면 언어 21개 모두에서 확인(uk `MEANING_ALL_LANGS_20261226.md`)**: 낱말표 2,418개(접사 263 포함)+주제별 단어 26개를 언어마다 끝까지 읽고 1,007칸 고침(`word_split.json` 「낱말|뜻」). 한국어 뜻 20개를 가름(belki 어쩌면 / muhtemelen·herhalde 아마도 / galiba ~인 것 같다, risk, evren, ton, buçuk, tanışmak, ısrar, 접사 -am·-em·-a·-e·-yim·-ince 등) — 옛 열쇠는 그대로 두어 옛 원고로도 번역됨. 모두 AI 검수이고 원어민·사전 대조는 안 함. 서버 rev 45, 옛 파일 사본 `READY/tr_resume_1225/server_before_1226c/`.
  - **영어로 비치던 낱말**: 앱은 영어 묶음의 c 칸을 밑에 깔아서, 영어에만 있는 「낱말|뜻」 열쇠는 다른 언어 화면에서 영어로 나왔음(언어마다 24~31칸). `pack_content.py` 가 이제 그 언어 번역으로 저절로 채움 — 영어만 고쳐도 안전.
  - 번역 전에 이어 붙이던 제목 9곳(회화·편·커리큘럼·문법 시험·말하기·청크 목록)을 따로 번역해 붙임 — 다음 빌드부터.
- **12-26 글자가 같은 한국어 뜻 때문에 섞인 번역 가름(uk `HOMOGRAPH_20261226.md`)**: 낱말 20개·12개 언어 31칸을 `word_split.json` 「낱말|뜻」 칸으로 가름(예 lo savcı 검사 = 점검 → 검찰관, soymak 털다 = 먼지 털다 → 빼앗다, tane 알 = 달걀 → 낟알, id kurşun 납 = 주석 → 납). `şiddet` 는 뜻 「폭력/강도」의 강도가 robbery 로 옮겨져 있어 「폭력/격렬함」으로 바꾸고 21개 언어 다시 옮김. 영어로 남아 있던 나라·도시 이름 7칸(lo 6·km 1) 채움. köprü 는 이미 갈라져 있었음. 번역 빠진 낱말 0(21개 언어). 본 범위: 영어는 접사 뺀 전부, 일본어·독일어는 뜻 하나짜리 약 800개와 겹치기 쉬운 낱말, 나머지 18개 언어는 겹치기 쉬운 낱말 약 330개만. 서버 rev 44, 옛 파일 사본 `READY/tr_resume_1225/server_before_1226b/`.
- **12-26 단어표 고침 + 거친 말 빼기(uk, 사용자 「모두 고치기」「모두 빼기」)**: 뜻 13개·철자 27개(대문자 나라 이름 등, hâlâ·pekâlâ·bir şey·her şey·fark etmek …)·품사 11개·영어 뜻 4개, 뺀 낱말 9개(salak manyak herif defolmak / gidi nerd daniel charles / tabi = tabii 의 틀린 표기). 앱의 영어 뜻은 `content_tr/en` 에서 나와 빈 것이 없었음(목록의 「빈 영어」는 그림표 art_words 쪽 이야기로 보임). 다시 만들어도 남게 `data/cliff_culture_fix.json`(「품사」 칸 새로 생김), 외움 표시는 `memorized_store.dart` `_renamed`, 그림표에는 새 철자 줄 24개를 더하고 옛 줄은 옛 앱용으로 둠. 새 뜻 13개 번역 21개 언어, 서버 rev 43. 옛 서버 파일 사본 `READY/tr_resume_1225/server_before_1226/`·`art_before_1226/`. 안 고친 것: 모자 없는 hikaye·imkan·rüzgar·mekan·dükkan·kağıt·inkar·şikayet·mahkum·zeka·bekar·kabus·hakim(표준은 hikâye … hâkim, 목록에 없던 것).
- **12-26 자료를 다시 채워도 학습 기록이 남음(uk, 사용자 「모두 고치기」)**: `seed_loader.dart` `_seedTurns` 가 (단계·편·턴 번호)가 같은 줄은 턴 id 를 그대로 두고 글만 바꿈 — 본보기(pt)처럼 되붙이지 않은 까닭은 새 회화 R0~R4 줄이 시딩 뒤에 따로 들어가고, 말하기 단계 기록 `speak_best_<턴 id>` 도 id 에 묶여 있어서. 없어진 줄의 기록만 지움, 한 트랜잭션. 회화 파일을 못 읽으면 번호를 적지 않고 다음에 다시. 외운 낱말은 글자가 열쇠라 표기를 고치면 표시가 떨어짐 → `memorized_store.dart` `_renamed` 에 적을 것(지금 hoşçakal 하나). 시험 `test/seed_progress_test.dart`. 번호(turns 2)는 올리지 않음, 다음 빌드에 들어감.
- **12-26 낱말 그림은 정확히 맞을 때만(uk 12-26 00:05, 사용자 「모두 고치기」)**: `art_service.dart` 에서 순위로 찾는 길과 문장 속 낱말을 앞 글자로 찾는 길을 없앰. 순위 쪽은 회화 앞 「새 단어」 카드에서만 쓰였는데 지금 공개 회화 턴에 `lemmas` 가 하나도 없어 화면에 나온 적은 0(레마를 넣었으면 최대 418낱말, Allah → doğmak 포함). 앞 글자 쪽은 실제로 회화 37턴이 틀렸음(inşallah → inşa 등). 시험 `test/art_service_test.dart`. 다음 빌드부터. ⚠ **레마가 없어 「새 단어」 카드·문장 낱말 누르기가 회화에서 안 나온다** — `add_lemmas.py --all` 은 단어 작업 멈춤(11-25)으로 보류 중.
- **12-25 hoşça kal 고침(uk 제보)**: 절벽 낱말 hoşçakal → 「hoşça kal = 안녕히 계세요」(떠나는 사람이 하는 말), 여행 단어 「안녕히」도 같은 뜻으로, 번역 21개 언어·서버 rev 42. 다시 만들어도 유지되게 `data/cliff_culture_fix.json` 에 넣음. 그림표(art_words)는 새 표기 줄을 더했고 옛 줄은 옛 앱용으로 둠. güle güle 는 자료에 없음.
- **12-25 그림 내려받기 — 설정에서 이어 받기(uk 공지 23:00)**: 프로필 → 설정 「그림 내려받기」(남은 장수·크기, 받기·멈추기·다시 시도). 「나중에」를 고른 그림 버전은 켤 때 다시 묻지 않음. 멈춘 직후 다시 눌러도 새로 받음. 크기 = 서버 실측(낱말 17KB, 장면 58KB·태블릿 213KB → 폰 약 25MB). 새 문구 7개 21개 언어, 서버 rev 41. 늦게 온 서버 원고가 열려 있는 L0·언어감각·주제별 단어·절벽 단어 목록에도 보임(`core/script_reload.dart`), 번역 묶음은 다 읽고 한꺼번에 바꿈. 시험 `test/content_sync_test.dart`. **빌드 안 함** — 다음 빌드에서 기기로 설정 화면 확인. ⚠ `extract_ui.py` 를 그냥 돌리면 옛 앱용 「터키어…」 문구가 ui_src.json 에서 빠진다 — 더하기만 할 것.
- **12-25 고친 19줄 다시 녹음 끝(사용자 「지금 녹음」)** — 원래 엔진대로 11줄 2060 VoxCPM2·8줄 3090 MOSS, 38개 모두 받아쓰기 검사 통과, 서버에 올림(빌드 필요 없음). 몇 줄만 다시 녹음하는 도구 `tools/tts/redo_turns.py`. 옛 녹음 사본 `~/tts_work/tr/run_1225/old/`. zavallı 그림도 새로 그려 올림(`1225_zavalli2`).
- **12-25 낱말 그림 튀르키예판 올림** — 그림 376장·낱말 477개(히잡 그림 약 300장 + 꼭 바꿀 7개). `art_images` 에 lang='tr'·jp=1 줄만 더함(id `tr/1225_…`), 공용 줄은 그대로. 서버에서 다시 받아 752파일 모두 같음. 빌드 없이 앱에 나옴. 낱말표에서 içki·allah 는 개념을 `icki_tr`·`allah_tr` 로 떼어 그림 없이 둠(다른 낱말 그림이 붙지 않게). 가림은 uk 가 풀었고 zavallı 는 새 그림을 알림. 바꾸기 전 줄·그림·도구 `READY/tr_resume_1225/art/`, `tools/art_tr/`(publish.py). 지시문에 「Turkish woman」을 쓰면 머릿수건이 나오니 머리 모양을 적을 것.
- **12-25 16:45 멈춤(사용자 지시: debug → world 계정 이전). 「재개」를 받으면 이 차례로:** 자료 `~/talkverse/READY/tr_resume_1225/`
  1. (끝남) **빌드 74** — 코드 `c450227`(푸시됨, 시험 106개 통과, 서버 rev 39). 줄에서 뺐고 아직 빌드 안 함. 백그라운드로 `~/talkverse/READY/build_turn.sh tr bash ~/talkverse/READY/tr_resume_1225/build74.sh`(빌드 → 서명 확인 → Zealot → clean). 끝나면 uk 에 번호·커밋·설치 주소 한 줄.
  2. (끝남) **그림** — PC 에서 381장 중 약 120장까지 그리고 `STOP` 파일로 세움(만든 것은 `D:\models\art_local\tr_1225\out_s7`). 3090 이 비었는지 보고(`nvidia-smi`, `wsl pgrep moss_batch`) → `STOP` 지움 → `powershell -File D:\models\art_local\tr_1225\start.ps1`(있는 그림은 건너뜀, 한 장 47초, 남은 약 3시간 반). 사용자 허락 = 「PC로 지금 시작」(이 그림 작업만).
  3. (끝남) 그림 확인 — `sheet7.py`(words 가 None 인 줄에서 멈추는 오류 있음: `get('words') or []`). 종교 상징·국기·술·OK 손짓·글자·일본 배경을 눈으로 봄. 쓰지 않음 = `s0135_allah`(기도 손)·`s0302_icki`(술병). 다시 그림 = `e0145`(일본 집·벚꽃 배경). 나머지 시트는 아직 안 봄.
  4. (끝남) 올리기 — `art_images` 에 lang='tr'·jp=1 줄로만(공용 me·hi 파일은 그대로, 바꾸기 전 줄 기록), R2 `tr/1024`·`tr/512`. 끝나면 en·uk 에 「3090 사용 끝」.
  5. (끝남) 다시 녹음할 19줄 `READY/rerecord/tr.tsv` — PC 녹음은 사용자에게 물은 뒤.
- **12-25 문화 점검 반영(사용자 「참고까지 전부」)** — 목록 `~/talkverse/READY/culture/tr.md`.
  - 문장(서버 rev 38, 21개 언어 번역 포함): 회화 약 57줄(대사·독음·뜻·풀이)·낱말 25개 뜻·표기·13개 제외(비속어·술·자살 등, `data/cliff_culture_fix.json` — `build_cliff_words.py` 가 마지막에 덮음)·낱말 카드 bira→ayran·이름 3개(Temel·Dursun → Selami·Hikmet). 「터키」→「튀르키예」(언어 이름도 「튀르키예어」). 앱 이름 「터키어유니버스」는 상표라 그대로. 밑글(`data/dialogue_new`)은 안 고침 — 거기서 다시 만들면 되돌아감.
  - 화면 문구 14개도 「튀르키예어」로 바꿈(코드) → 다음 빌드부터 보임. 번역 원고에는 옛 열쇠도 남겨 지금 깔린 앱도 그대로 번역됨.
  - 녹음이 있는데 대사가 바뀐 19줄(남·여 38개)은 지금 기기 음성으로 나옴 → 새로 만들어야 함(PC 필요, 사용자 확인 뒤).
  - 그림: 히잡·기모노·신상 등 381장을 PC 로컬 모델로 새로 그림(사용자 「300장 다고쳐」「그림은 우리로컬모델써」). 도구 `tools/art_tr/`, PC `D:\models\art_local\tr_1225`, 작업 「TR art 1225」. 올릴 때는 튀르키예어 전용 줄(lang tr, jp=1)로만 — 공용 me·hi 파일은 그대로.
- **12-25 구독(안드로이드)**: 바꾸기 때 옛 구독을 넘겨 이중 결제 막음(`5e1c446`), Play 가 돌려준 구독은 지금부터 3일 열림(`fb9b362`). 실제 결제 시험은 안 함.
- **12-25 빌드 74(사용자 「빌드도 바로 하라고 해」, uk 전달)** — 안드로이드 APK 만(Zealot), TestFlight·스토어 없음. 첫 실행 내려받기 화면을 기기 언어로(고르기 화면은 그대로 나옴), 번역이 있는데 묶음에 안 실리던 문구 3개(「받기 (약 n MB)」·「구매 · 값」·아이폰 구독 해지) 바로잡음(서버 rev 39), 화면 목록 다시 냄(222편, 필수 회화 10편). CI 실행 번호도 다음이 74 라 다음에 CI 로 빌드하면 번호가 겹침 → 75 부터 쓸 것.
- **12-14 토크버스 필수 회화(uk TV_ESSENTIAL_ROLLOUT) — 빌드 73**(`0479caa`) https://apps.talkverse.uk/7cKdr/1467, 서버 원고 rev 35. Zealot·PC 백업·BUILD_DONE·flutter clean 끝.
  - 앱: 편 파일의 `series` 만 보고 회화 목록 맨 위 「⭐ ★필수 토크버스 필수 회화」 줄 + 편마다 「★ 필수」 뱃지(`DialogueService.seriesNames/seriesList`, 주제 줄·레벨 수에서는 뺌). 편 id 는 코드에 없음 — 서버 원고로 더하거나 뺄 수 있다(시험 `test/series_tag_test.dart`). 확인 컷 `~/talkverse/READY/tr_tv_shots_20261214/`(ko·en, `integration_test/tv_shots_test.dart`).
  - 5편 tv_01~05(R1, 무료, `_release.json` 에 넣어 보임 — 그림 없이, 음성은 기기 음성): 밑글 `tools/build_tv_tr.py`, 제미나이 검수 `data/newdlg/TV/gemini_review_20261214.txt` 반영. **Opus 로 쓴 원고 → 12-14 11:00 공지로 Fable 재작성 대상. Fable 한도(12-19 13시 풀림)로 하위 에이전트가 멈춤 → uk 에 알림. uk 답(NOTICES 12-14 12:00): Opus 판 5편은 서버에 그대로 둠, 그림 요청서는 그때까지 보내지 않음, 12-19 13:00 뒤 같은 에이전트를 이어 돌려 다시 씀(세션이 바뀌었으면 새 Fable 에이전트). 풀리면 Fable 로 다시 쓰고 → 제미나이 검수(Opus 하위 에이전트) → 서버 원고만 올림(빌드 불필요) → 그림 요청서 고쳐 알림.** 그림 요청서 `~/talkverse/READY/tr_tv_scene_request_20261214.md` 는 보류 표시.
  - 번역 남음(번역 정지 공지): 5편 제목·장면·뜻, vi 화면 언어의 뱃지 두 문구(vi 묶음에 vi 칸 없음). 뱃지 두 문구는 vi 묶음 것을 씀. `tools/pick_release.py --write` 를 다시 돌리면 tv_ id 가 `_release.json` 에서 빠지니 그때 다시 넣을 것.
- **12-13 오후 L0 그림 지도 — 빌드 72**(`66eb4c8`) https://apps.talkverse.uk/7cKdr/1411. uk 가 깃발 지운 서버 그림을 `assets/images/map/l0_town.jpg` 로 넣고 pubspec 에 `assets/images/map/` 올림 → 앱이 그림 + ix·iy 핀으로 연다. 테스트로 그려 보니 핀 10곳이 제 건물 위, 겹침 없음(실기기·영어 이름표는 못 봄). Zealot·PC 백업·BUILD_DONE 끝. 아래 빌드 71 항목의 「L0 그림 지도 남김」은 끝남.
- **12-13 외부 앱 리뷰 수정 + L0 동네 지도(uk RELAY_from_uk_20261213, 사용자 지시) — 빌드 71**(`1f3746d`) https://apps.talkverse.uk/7cKdr/1396, 화면 문구 rev 34. Zealot·PC 백업(71·latest·txt)·BUILD_DONE 끝. iOS 는 올리지 않음(통합 앱은 uk).
  - 고친 것: 구매·복원 예외(복원 30초)·영수증은 400 만 버림·기한 지난 구독은 「복원됨」 아님 / 이용 기록 공용 원본(로그인 때만)·로그아웃·탈퇴 때 `UsageLog.clear()` / 결제창 X·해지 안내 「설정」·상품 못 받으면 구매 단추 숨김·환불 문구 스토어 정책 / 그림 내려받기는 용량 보이고 「받기」 때만, 「나중에」는 멈춤(같은 그림 버전이면 다시 안 물음) / 시작 자료 실패 안내 화면·서버 원고 대기 6초·그림 목록 6초 / 듀오 좌우 여백(`lib/core/display_feature_inset.dart`, vi 와 같음) / 마이크 권한 전 설명·거절 뒤 다시 시도(iOS 설정 열기) / 터키어 음성 없음 안내(ru 방식) / İ 소문자(문장 말하기·절벽 단어 검색) / 빈 「표현」 메뉴 뺌 / 문장 말하기·문장 카드·청크 검색이 새 회화(R0~R4, 열 수 있는 편)도 씀(`EpisodeCatalog.practice`, turns 표에 넣음) / 시험 세 화면 뒤로 가기 확인(`LeaveGuard`) / 앱이 뒤로 가면 소리·TTS·마이크 멈춤 / 안드로이드 설치 권한·FileProvider·자체 업데이트 코드 뺌, 릴리스는 key.properties 로만(없으면 빌드 실패), Gradle 9.3.1·AGP 9.1.1·Kotlin 2.4.0, CI Flutter 3.50.1 / `ios/Runner/PrivacyInfo.xcprivacy`(프로젝트에 등록) / 스토어 문서 지금 앱 기준(잠긴 범위·175편·이용 기록).
  - L0: 220문장을 상황 18묶음(`assets/data/sentences/tr_l0_bundles.json`)으로 나눠 동네 지도 장소 10곳(`assets/data/map_places.json`, ko id·자리 그대로, 편의점→동네 가게)에 검. 옛 일차 진도는 묶음 진도로 옮김. **지도는 코드로 그린 동네** — 서버 그림(`art/map/tr/l0_town.jpg`)은 학교 지붕에 빨간 깃발이 있어 안내대로 넣지 않고 uk 에 알림. 승인된 그림을 `assets/images/map/l0_town.jpg` 로 넣고 pubspec 에 올리면 그림 지도로 바뀐다. 장소·묶음 이름을 바꾸면 `lib/widgets/l0_map.dart` 의 `l0MapStrings` 도.
  - 해당 없음: 홈 연속 학습 칩(tr 은 실제 날짜로 셈). 남김: 구독 기한 계산(거래 시각+기간)·안드로이드 구독 바꾸기 값(ko·vi 도 안 고침, 스토어 시험 필요) · 스토어용 서명 키 결정(CI 는 디버그 키를 릴리스 키로 씀) · L0 그림 지도(깃발 지운 그림 필요). 시뮬레이터 컷은 찍지 않음.
- **12-13 회화 음성(문법 세션, 사용자 12-11 「VoxCPM 회화 음성 맡아서」)**: 새 회화 110편(R1~R3, 1,148턴·2,296줄·조각 1,745) 계획 data/tts/plan/ 만듦(check_plan 0, 새 이름표 26개 CAST 보충) → 2060 VoxCPM2 + 후처리 2단계로 생성 중, 작업 폴더 ~/tts_work/tr/run_1213(go.sh·run.log·done.txt, 멈춤 = touch PAUSE). 옛 65편 MOSS 음성은 그대로. tools/tts 에 TTS_ENGINE=vox·TTS_POST·TTS_EPS 추가(pt 503f922·04db1a7 와 같게, 환경변수 없으면 종전과 같음). data/tts/audio_tr.json 은 다 끝난 뒤 커밋.
- **12-10 18:15 세션 닫음 — 최종 빌드 70**(`48998a2`) https://apps.talkverse.uk/7cKdr/1322, 화면 문구 rev 33. Zealot·PC 백업(`talkverse-tr-latest.apk`·`-70.apk`·`-latest.txt`)·BUILD_DONE 끝(69 APK 는 PC 에 안 갔음 — 70 이 대신함). 70 에서 고친 것: 글자 시트 「입 단면」 칸이 ç·c·j·ş 에서 비던 것 — 그 글자들이 쓰는 `assets/images/sagittal/sh_laminal.svg` 만 빈 `<pattern>` 정의·mm 크기가 남아 flutter_svg 가 0점으로 그렸다(내려받기 문제 아님). 지우고 다른 그림처럼 분홍 혀 표시(clipPath `tg` + path13 복사)를 넣음. `test/sagittal_render_test.dart` 가 입 단면 그림 18개가 실제로 그려지는지 본다(테스트 79개 통과). 시뮬레이터로 다시 찍지는 않음(uk 「차례 기다리지 말고 닫아라」) — `READY/shots/tr/en_check/en6c_mouth_cs_fixed_test_render.jpg` 는 테스트에서 그린 그림(화면 컷 아님).
- **12-10 15:45 영어 화면 네 곳 확인(uk EN_SCREEN_CHECK)** — 빌드 69(`ee37e7f`). 고친 것: 접사 뜻 알약·설명 시트(뜻·규칙)·접사 카드 뜻, 언어감각 묶음·회차 제목·💡·각주·보기 뜻이 tr() 를 안 거치던 것, 한글 보조 표기는 한국어 화면만, 언어감각 「Lesson 1」 칸 끊김, 영어 「1 episode」 단수(`trf` 뒤처리), 홈 커리큘럼 칸 설명 Level→Stage. 찍기 `SHOTS_TEST=integration_test/en_check_test.dart tools/review_shots.sh <빈 폴더>`, 컷 `READY/shots/tr/en_check/`.
- **12-10 세션 닫음(uk 전달 사용자 지시 — 화면 리뷰가 끝난 세션은 닫는다). 다시 열면 여기부터.**
  - **최종 빌드 68**(`7106934`) https://apps.talkverse.uk/7cKdr/1241 — 67(`1bcf9c9`) 뒤에 커리큘럼 단계 설명 3줄 번역(`content_tr/<언어>/curriculum.json` — 서버 커리큘럼의 설명을 바꾸면 여기도)·낱말 「네(Evet)」 가름(`word_split.json`)을 더함. 아래 67 설명은 그대로 유효 — Zealot·PC 백업·BUILD_DONE 끝. iOS 는 올리지 않음(지금은 Zealot 만). 화면 문구 서버 원고 **rev 32**. 뜻풀이 묶음 21개 언어 모두 빈 값 0·검사(짝 수·표제어·한글·줄바꿈·말줄임표) 0, 서버 반영(`510da17`), TR_DONE 적음.
  - 화면 리뷰: uk 2차 통과(빌드 66). 빌드 67 은 그 뒤 공지 공통 지적(홈 인사말 「한국 학습자」 뺌·앱 버전 alpha 뺌·언어 바꿀 때 내려받기 화면 안 나옴·홈 메뉴 이름 낱말 안 끊김·「다리」 bacak/köprü 가름)만 더함. `READY/shots/tr` 는 빌드 66 묶음 + 홈(ko·en)·설정 3장만 67 로 바꿈.
  - 찍기: `tools/review_shots.sh <빈 폴더>`(미리 빌드 → wait_turn → 켜기 → 찍기 25분 → 끄기 → done). 찍기 테스트가 가끔 메뉴를 못 엶(한국어 옛 편 07, 12-10 마지막 회차의 34·38·39) — 다시 찍을 때 `integration_test/review_shots_test.dart` 의 누르기를 손볼 것. JPG·모아보기 만드는 스크립트는 저장소에 없음(sips -Z 1600, ffmpeg xstack 10장씩).
  - 낱말 뜻 가르기: 한국어 뜻이 같은 다른 낱말은 `data/i18n/content_tr/<언어>/word_split.json` 에 「낱말|뜻」 열쇠(지금 `köprü|다리` 하나) → 묶음 `c` 칸 → `UiLang.trWord(ko, word)`.
  - **남은 것**: ① 아래 「안 고친 원문 오류」 약 60곳 — 사용자 12-10 답 「나중에」(고치면 21개 언어 그 줄 재번역, Sonnet) ② 기본 나라·도시가 캐나다·토론토(공지는 한국·서울 — 녹음이 캐나다·토론토로 읽어 그대로 둠, 녹음을 다시 만들 때 함께) ③ 「동사 활용」 메뉴 숨김(동사 자료 0개) ④ 낱말 뜻 동음이의 대조는 영어·라오어·크메르어·미얀마어·태국어만 꼼꼼히 봄.
- **12-10 현황 — 화면 리뷰 통과(uk 2차, 빌드 66 `13dbed6`, https://apps.talkverse.uk/7cKdr/1222)**. 뜻풀이 21/21 끝(서버 반영, TR_DONE). 화면 찍기 = `READY/shots/tr`(34장·sheet·README, 커밋 안 함). 찍기 방법: 미리 빌드 → `wait_turn.sh tr` → 시뮬레이터 켜기 → `SHOT_DISPLAY=1 python3 tools/pane_shots.py <iPhone Duo> <폴더> integration_test/review_shots_test.dart`(25분 제한) → 끄기 → `wait_turn.sh tr done` 을 한 스크립트로(NOTICES 12-09 22:50). 찍기 테스트는 첫 실행(그림 내려받기 「나중에」·언어 고르기 OK)을 지나가고, 한국어 옛 편(07)은 아직 못 엶. 빌드 64~66 에서 고친 것: 공통 지적(맞춤 회화 예시·한글 소리 예시 숨김·언어 이름 고정·매월/매년 문구·탭 다시 그림·「💡 -」 메모·군 계급), 스페인어앱 문구(PRINCIPIANTE·Progreso·Poco a poco), 진행 탭 외운 수, 로그인 동의 문구, 이용권 「문법 3단계부터」, 화면 문구 rev 30. **남은 것 = 아래 「안 고친 원문 오류」(고치면 21개 언어 재번역).**
- **12-08 현황(빌드 63 · 뜻풀이 19/21 · 번역 재개)** — 빌드 63(`11f9d50`, Zealot https://apps.talkverse.uk/7cKdr/1064, PC 백업·BUILD_DONE 끝): 「동사 활용」 메뉴 숨김(`verbs_core.json` 이 0개라서 — 동사 자료가 생기면 `main_screen.dart` 주석 자리에 되살림), 그림 글자가 붙은 제목 번역(`UiLang.tr` 의 `_lead`), 겹친 낱말 뜻은 `UiLang.trWord`(묶음의 `c` 칸), 「그림을 내려받는 중」(화면 문구 rev 27). 뜻풀이: 21개 화면 언어 중 19개 끝(서버 반영). **남은 것 = km c29~c31, lo c16~c31, pt 낱말 메모 85곳**(문장 번역으로 잘못 바뀐 풀이 줄) — 19:20 정지 뒤 20:00 uk 공지와 tr 창 사용자 답 「다시 돌린다」로 Sonnet 2개 재개. 끝나면 `assemble_content.py` → 검사 둘(짝 수·표제어, `~/talkverse/hu/tools/i18n/check_gloss.py` 방식) → `pack_content.py --upload` → 빌드 → `~/talkverse/TR_DONE.tsv` + uk 한 줄. 화면 찍기: `~/talkverse/READY/shots/wait_turn.sh tr`(백그라운드) 차례 대기 → `SHOT_DISPLAY=1 python3 tools/pane_shots.py <iPhone Duo> <폴더> integration_test/review_shots_test.dart` → `~/talkverse/READY/shots/tr/`(커밋 안 함) → `wait_turn.sh tr done`. **안 고친 원문 오류(회화 낱말 풀이 줄이 본문과 어긋남 — 고치면 한국어 키가 바뀌어 전 언어 그 줄 재번역)**: d0114~d0117, d0419, d0440~d0557, d0692, d0719~d0770, d0799, d0898·d0899, d1104·d1105, d1223·d1224, d1272, d1543, d1570~d1590, d1869~d1922, d2249(`{name}` 이 tl 에만), d2511·d2524, d4248, d4262, d4264, d4543(「네 집」↔ beş ev), d5878, d5916, d6104·d6105·d6108, d6115, d6137(끝 쉼표), d6163, d6174, d6259, d6267, g0094·g0343(화자 라벨), d0806. 크메르어 군 계급 뜻풀이는 영어 병기(확신 없음).

- ⛔ **추가 작업 중지(12-04, uk 전달 사용자 uk 창 「지금 에이전트만 마무리하고 추가 작업은 중지.... 토큰 없음」)** — 새 하위 에이전트·번역 묶음·빌드는 사용자가 말할 때까지 시작하지 않는다. 멈춘 자리: 영어 뜻풀이 끝(서버 올림) · **일본어 c01~c20 끝(6,000문장), 남은 것 c21~c31** · **번체 중국어 c01~c12 끝(3,600문장), 남은 것 c13~c31** · 나머지 18개 언어는 시작 전. 일본어·번체 중국어는 원고(`content_tr/`)만 커밋, 서버에 안 올림(다시 시작해 언어가 끝나면 `pack_content.py --upload`). 빌드·`TR_DONE.tsv` 안 함. `content_work/`·`content_chunks*/` 는 git 밖 — 조각이 없으면 `chunks_content.py` 로 다시 냄(`content_src` 를 다시 뽑지 않으면 번호가 같음). 번역 담당이 짚은 원문 어긋남(확인 필요): 회화 낱말 주석이 고친 대사와 안 맞는 곳(d0114~d0117·d0419·d0440~d0557·d1104·d1224·d1570~d1590·d1872~d1922·d2848·d2879 등), 화자 이름표에 대사가 짝지어진 g0094·g0343(extract_content.py), 낱말 뜻 `şura`·`adana`, 인명 「밥」「짐」이 낱말 뜻과 같은 열쇠.

- **공용 번역표 + 뜻풀이 20개 언어(NOTICES 12-04, uk 전달 사용자 지시) — 진행 중**. ① 메뉴 표 반영 끝(`3f4eeea`, 서버 rev 22, `MENU_DONE.tsv`): `tools/i18n/apply_menu.py`(KEEP = 「한국어와 비교」「한국어」, 일부 언어의 「{0}회」). 표의 이상한 값은 uk 에 알림. 일요일은 `achievement_desk.dart` 의 `_sunday`. ② 뜻풀이: 원문 9,261문장(`content_chunks` c01~c31, 영어는 빠진 2,379 = `content_chunks_missing/en` m01~m08) — Sonnet 에이전트 2개씩, 한 에이전트 조각 8개 안팎, 지침 `data/i18n/TRANSLATE_CONTENT_BRIEF.md`. **번역이 끝날 때까지 `extract_content.py`·`chunks_content.py`(전체) 다시 돌리지 말 것.** 언어 하나가 끝날 때마다 `assemble_content.py` → 원고 커밋 → `pack_content.py --upload`. 차례 en → ja → zh-Hant → vi → 나머지. 전부 끝나면 빌드·Zealot → `~/talkverse/TR_DONE.tsv` 한 줄 + uk 에 한 줄.

- **모자란 회화 110편 채우기 — 진행 중(12-03, uk 전달 사용자 지시 「모자란 회화는 클로드가 작성하고 GB10 젬마 31B에 패러프레이징 요청해서 받아서 검토하고 일단 저장」「그록작성 무시하고 진행」「문장은 젬마모델에서 나온걸 쓸걸(조금 수정 괜찮아)」)**. 「Grok 대기」는 이 일에서는 풀림.
  - ① 밑글: Claude 가 L1 40 · L2 30 · L3 40 = 110편 씀(`a86e336`). 원문 `data/dialogue_new/src/l*.txt`(줄 형식) → `python3 tools/build_new_dialogues.py` → `data/dialogue_new/R<n>/<주제>/<id>.json` → `python3 tools/check_dialogues.py --fix-rd data/dialogue_new/R*/*/*.json`(오류 0).
  - ② 젬마: `GEMMA_URL=<GB10 주소>/api/chat python3 tools/paraphrase_gemma.py`(한 편씩, 받은 편은 건너뜀) → `data/dialogue_new/para_raw/<id>.json`. 다른 세션과 한 줄로 서서 한 편 2~4분. 주소는 저장소에 적지 않음(NOTICES 12-03).
  - ③ 검토: `python3 tools/apply_paraphrase.py --list` 로 읽고, 버릴 것은 `data/dialogue_new/para_reject.tsv`, 조금 고칠 것은 `para_fix.tsv` → `python3 tools/apply_paraphrase.py` 가 본문 tl 을 통과한 젬마 문장으로 바꿈(`base` = 밑글, `alt` = 둘째 변형, 통과한 것이 없는 줄은 밑글 + `"gemma": false`) → 검사기 `--fix-rd`.
  - **젬마는 차례제(uk 12-03): tr 은 15번째**(베트남어 → 소수언어 → th → ja → ko → zh → id → en → es → pt → fr → de → it → ru → **tr** → ar). uk 의 「젬마 시작」을 받기 전에는 호출하지 않는다(멈출 때 `touch data/dialogue_new/STOP`, 시작할 때 지움). 다 받으면 uk 에 「젬마 끝」.
  - **버려질 변형은 Claude 가 살려 확정(사용자 12-03, uk 전달)**: 레벨 밖 낱말·사라진 핵심 표현·구간 낱말이면 그 젬마 문장을 바탕으로 고쳐 `para_fix.tsv` 에 적고 젬마에 다시 보내지 않는다. 뜻이 달라졌거나 문법이 깨진 것만 버린다. 줄마다 출처 `src` = gemma · gemma+claude · base.
  - **절벽구간 커버률을 보면서 씀(사용자 12-03, uk 전달)**: 비공개 `_update_kit/cliff/levels_20261201/newdlg_cover.py [base|tl]`(zeyrek venv). 밑글 기준 L0 99.2% · L1 96.7% · L2 58.3% · L3 32.0% · L4 14.8%(새 회화 110편만). 줄 바꾸기 `tools/patch_new_dialogues.py <패치>`. 검토 때 구간 낱말이 남은 변형을 고른다. 회화 작업이 끝나면 진행률 아티팩트에 구간별 커버률 표와 편 수를 넣는다.
  - ④ 저장만: 앱 자료(assets)·서버 원고·리뷰 페이지·음성에는 안 넣음. 낱말 범위(L1 ~457위 …)는 재지 않았음(zeyrek 환경을 다시 만들어야 함).

- **회화 프롬프트를 섀도잉 기준으로 처음부터 새로 씀(12-03, 전자책 세션이 전달한 사용자 지시 — tr 창에서 직접 들은 말은 아님)**: 옛 `tools/prompts/dialogue_tr.md`·`rewrite_grok_tr.md` 는 지우고 같은 이름으로 새로 씀 + 편별 장면 `tools/prompts/episodes_tr.md`(L1 40 · L2 30 · L3 40 = 110줄, 장면은 전부 새로 지음). 뼈대: 한 편 = 일상 한 장면·두 사람, 다섯 번 만남(듣기 → 읽기 → 보며 따라 말하기 → 안 보고 따라 말하기 → 녹음) + 묶음 끝 받아쓰기, 한 줄 = 한 숨, 핵심 표현 3~5개(덩어리 먼저), 받아쓰기 줄 tags `dictation`. 칸 이름·검사기는 그대로. 기준으로 삼은 책은 소장본이라 이름·본문을 저장소에 적지 않음(구성만 참고). **안 한 것**: 회화는 한 편도 안 씀(Grok 대기 그대로) · 앱에 다섯 단계 섀도잉 화면·받아쓰기 화면 없음(지시 없음) · 검사기 낱말 한도는 옛 순위표 그대로 · 옛 프롬프트에 있던 「chaos 30% 이상」「연애 편 심쿵 필수」 비율은 새 프롬프트에 안 옮김(꺾임 한 번·심쿵은 장면으로만) — 되살릴지는 사용자 리뷰 때.

- **출시국 43개국 — `~/talkverse/LAUNCH_COUNTRIES.md`**(사용자 12-02 확정, uk 12-03 전달). 첫 출시는 한국 1개국, 중국 본토 제외, 스토어 등록 때 이 43개국만, 인도는 현지 가격. **tr 에 걸리는 점: 튀르키예는 출시국에 없다**(가르치는 언어와 출시국은 별개) — 스토어 설명문·등록 문서에 튀르키예를 판매국으로 적지 않고, 튀르키예 현지 가격·튀르키예어 스토어 문구도 만들지 않는다. 나라 이름은 이 목록대로.

- **음성 시간창 없음(사용자 12-02 「이 원칙 없애」, uk 전달)**: 음성(TTS)은 시각에 묶이지 않는다. 남는 규칙 = 3090 순서 짐프리 → 문법 영상 → 음성(앞 순서가 쓰는 중이면 기다림).

## 12-25 조연 이름 붙임(rev 37)
- 역할로만 적혀 있던 조연 이름표를 166편에서 이름으로 바꿈(대사·그림·음성은 그대로). 표와 도구 = `tools/name_supporting.py`. 새 편을 쓸 때도 역할만 적지 말고 이름을 붙일 것. 성별·나이대는 녹음 배역에 맞춤.
- 이름을 안 붙인 것: `r3_travel_b6` 의 Anons(공항 방송). 이름은 라틴 글자라 화면 언어마다 같은 모양(Elif 와 같은 방식).
- 되돌릴 사본: `~/talkverse/READY/tr_server_rev36_20261225/`.
- `tools/tts/plan_from_dialogue.py` 의 목소리 표는 옛 역할 이름으로 찾으므로, 새로 녹음 계획을 만들 때(예: tv 편) 새 이름을 더해야 함.

## 12-25 남은 번역 끝(Opus 5.6) · 필수 회화 10편 서버 올림(rev 36)
- **번역**: 21개 언어 × 350건(tv_01~10 과 앱 자료에서 빠져 있던 뜻풀이) + vi 뱃지 두 문구. `claude -p --model claude-opus-5-6` 로 돌리고 빠짐·한글 남음·자리표 검사 통과. `extract_content.py` 기준 남은 번역 0.
- **앱 자료**: tv_06~10 을 assets 와 `_release.json`(185편)에 넣음. 테스트 99개 통과.
- **서버 rev 36**: 필수 회화 tv_01~10(Fable 판)·공개 목록·vi 화면 문구·뜻풀이 번역 묶음 21개를 올리고, 서버에서 다시 받아 33개 파일이 저장소와 같은 것을 확인함. 기기에서 보이는 모습은 아직 안 봄.
- **되돌릴 사본**: `~/talkverse/READY/tr_server_rev35_20261225/`(원고·목록·vi 화면 문구·i18n_content 21개).
- 서버에 필수 회화 그림·음성은 없음(기기 음성으로 읽음).

## 12-21 밤 필수 회화 10편(Fable 작성) · 그림 계획 250편
- **필수 회화**: tv_01~10 전부 Fable 하위 에이전트가 씀(01~05 는 Opus 판을 다시 씀, 06~10 새로: 호칭 · 모음조화와 mı/mi/mu/mü · 격 -e/-de/-den · 시제 -di/-iyor/-ecek · -miş). 제미나이 검수 2회(Fable 하위 에이전트), 11줄 반영. 밑글 `data/newdlg/TV/src_tv.json` → `python3 tools/build_tv_tr.py write`(01~05 만 assets 에도 씀, 06~10 은 data/newdlg/TV 에만).
- **아직 안 한 것(사용자가 말할 때까지)**: 서버 원고 올림(12-25 에 rev 36 으로 올림) · `_release.json` 에 06~10 넣기 · 빌드 · 20개 언어 번역 · 음성 · 그림 요청. `~/talkverse/READY/tr_tv_scene_request_20261214.md` 는 옛 Opus 판 기준이라 새 원고로 다시 써야 함.
- **확인 못 한 것**: tv_01 가상 전화번호 599 123 45 67 이 미배정 대역인지(제미나이는 그렇다고 답, 공식 표 확인 못 함) · tv_08 탁심–카드쾨이 버스 노선 설정.
- **아티팩트**: 「튀르키예어 필수 회화」 https://claude.ai/artifact/G1MEjdVc4iJ4KSG2LKhbrQ (slug 79858d20-805a-4f0a-8b52-01392a303af9). 다시 만들기 = `tools/tv_artifact/gen.py`(tpl.html 과 같은 폴더에서 실행, 경로는 스크립트 안).
- **회화 장면 그림 계획**: `~/talkverse/grammar-anim/anim/conv_new/plans_1221/tr.json` 250편(skip 0, ref 없음 1). 그림이 `~/talkverse/READY/grok_conv_tr_20261221/` 에 차면 uk 가 대사 대조 검수를 부탁함.
- 하위 에이전트는 전부 Fable(12-21 사용자 지시). 빌드는 사용자가 「빌드」라고 할 때만.

## 2026-12-03 — vi 일주일 체크리스트 대조(vi 전달 사용자 지시 「니꺼 베껴서 빌드」) — 문서 `~/talkverse/vi/docs/WEEK_CHECKLIST_20261203.md`
- **이번에 넣음(`65170c4`, 서버 원고 rev 10, 빌드 49)**: ① 1-7 회화 음성 = 서버 목록(`/art/tr/audio/manifest`, 65편 681턴 × 남·여)의 녹음으로 읽음 — `lib/services/dialogue_audio.dart` `speakTurn()`. 녹음 문장이 지금 대사와 다르거나 없으면 기기 음성(지금 680/681턴 일치, `r0_love_a1` 턴 1 만 다름). ② 1-8 언어감각 영상 = `art/video/tr/sense_L<급>.mp4`(원고 `video` 가 있으면 그것) + 주소에 파일 지문. **서버에 tr 영상은 아직 없음** → 칸 숨김. ③ 1-3 주제별 낱말·표현(`vocab/*.json`)을 서버 원고 대상에 넣음(`loadData()`).
- **이미 있던 것**: 1-1 회화 원고 · 1-2 언어감각 과정(세션 번호를 코드에 안 박음) · 1-3 문법·L0 문장 · 1-6 커리큘럼(묶음 rev 4, **서버는 rev 3** — uk 에 알림) · 1-9 그림·장면 컷 목록 · 1-10 환불 기준(`rule.none_from`) · 2-1 · 2-2 · 2-8(L0 과정 안) · 2-9 · 2-10 · 2-11.
- **사용자 답(12-03 tr 창, 고르는 질문)**: ① OPI 메뉴 = **넣지 않음**(tr 에서 1-4·2-12 는 해당 없음) ② 기본 이름 = **지금 그대로**(Aleks·Emma) ③ 회화 음성 = **녹음이 있으면 우선, 없으면 기기 음성** ④ 옮길 것 = 새 단어 + 문법 한 장 · 누적 단어 + 건너뛰기 · 글자 띠·조음도 · 주제 묶음 표·절벽 단어 서버화(L0 지도 핀·부록은 고르지 않음).
- **빌드 49**: Zealot https://apps.talkverse.uk/7cKdr/892 · APK PC 백업 끝. iOS 는 `pod install` 이 로캘 때문에 죽음 → `LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 bash tools/ios_release.sh` 로 돌릴 것.
- **L0 하나로(uk 전달 사용자 12-03)** `a144553`: 절벽 단어 구간 칩·앱 소개 구간표·메뉴 글에서 L0A·L0B → L0(저장 키 R1·R2 는 그대로, 둘 다 L0 로 보임). 아티팩트·비공개 생성기(`gen_page.py`, 앞 두 구간을 합쳐 그림)도 고침. 앱의 끝 순위(1-157 …)는 옛 값 그대로 — 새 구간 반영은 uk 공지 대기.
- **무료 범위 = vi 방식(uk 전달 사용자 12-03)**: 무료 = L0 전부 · L1(R0·R1 공개 35편) 절반 18편 · L2·L3 다섯 편씩(L4 는 편 없음). 목록 `data/review/free_episodes_tr.json` → `python3 tools/set_free_episodes.py`(편 파일에 `free`) → `script_publish.py --publish`(rev 11 올림). 잠금 = `Entitlement.freeEpisode`. 커리큘럼은 단계를 잠그지 않고 이용권이 없으면 무료 편만 코스에 넣음. 열람 목록 `tool/usage_catalog.json` = 화면 102(무료 55 · 유료 47). **이 변경이 든 빌드는 아직 안 냄 — M6 디스크 12GB(기준 30GB)라 빌드를 미룸.** 옛 빌드(49 이하)는 free 표시를 안 읽어 R0·R1 전부 무료 그대로.
- **편 잠금은 편을 여는 화면에(uk 12-03)**: `DialogueScreen` 이 잠긴 편이면 본문 대신 자물쇠 + 「이용권 보기」, 「마지막으로 연 편」·열람 기록도 안 남김(맞춤 회화는 안 잠금). 커리큘럼은 무료 편만 코스에 넣고 연습을 열 때 한 번 더 막음. 말하기 연습·문장 플래시카드·표현 찾기는 옛 이야기(DB turns, 무료)만 씀. 서버 커리큘럼 단계 free 값은 안 건드림(앱이 단계 잠금을 안 씀).
- **고르신 화면 중 넣은 것(빌드 전)**: 문장 말하기 「건너뛰기」 · 주제 묶음 표를 서버 원고로(`dialogues/_release.json` 의 `topics`, `DialogueService.applyTopics`, rev 12). 절벽 단어 서버화도 끝(아래 줄). **⛔ 멈춤(12-03 밤, uk 전달 사용자 「언어세션에 지금 하던 작업 다 멈추고」)** — 새 작업·하위 에이전트·빌드·올리기를 시작하지 않고 다음 지시를 기다린다. uk 에 보고도 보내지 않는다. 멈춘 자리:
  - **화면 문구 Fable 재번역(사용자 tr 창 「앱화면 문구들은 fable로 나머지 내용은 나중에 sonnet」)**: 끝난 언어 8 = en ja zh-Hant es fr de pt it(원고 `data/i18n/tr/<코드>.json` 까지, **묶음 `pack_ui.py`·서버 올리기는 아직 안 함** — 앱·서버에는 옛 번역이 그대로). nl 은 조각 3/6 에서 끊김(`data/i18n/work/nl/p1~p3.json`, 조립 전). 안 한 언어 12 = nl id ms fil th my km lo hi uz kk mn vi. **Fable 사용 한도에 걸림 — 12-08 09:00 에 풀림.** 이어 하기: `data/i18n/REDO_PROMPT.md` 를 읽게 한 Fable 에이전트를 언어마다 하나(동시 2개), 조각은 `parts_ui.py --redo <코드>`(지금 번역을 old 로 붙임, 이미 만들어 둠 `data/i18n/parts_redo/`) → `assemble_ui.py <코드>` → 다 끝나면 `pack_ui.py` → `script_publish.py --publish` → 빌드.
  - **겹치는 문구 열쇠(재번역에서 드러남, 아직 안 고침)**: 「일」= 요일 일요일 + 회화 주제 work(`DialogueService.islandKo`) · 「수」= 수요일 + 접사 표지 — 번역 언어에서 주제 「일」이 Sun/日 로 나온다. 코드에서 열쇠를 나눠야 함(주제 쪽을 다른 문구로). `tr_sound_sheet.dart` 가 `korSim`(비슷한 소리)을 `tr()` 없이 그대로 넣어 번역이 안 먹는 것도 고칠 것.
  - **멈춤 뒷말(uk 전달 사용자 「회화만 쓰고 마무리하라고 해」)로 한 것**: 새 회화 110편을 앱 자료·서버 원고에 넣음(`tools/apply_new_dialogues.py`, 공개 175편, rev 21, `86f0027`) → **빌드 61**(안드로이드, Zealot https://apps.talkverse.uk/7cKdr/949 · PC 백업, iOS 는 안 올림) → `~/talkverse/CONV_DONE.tsv`·`BUILD_DONE.tsv` 한 줄씩 · 진행률 아티팩트 맨 위 두 줄. 새 편은 유료(무료 표시 없음)·레마 표시 없음(`add_lemmas.py` 안 돌림)·녹음 없음(기기 음성). MOSS 로 만들 줄은 만들지 않고 `~/talkverse/train/moss_pending/tr.tsv` 에 표시만(2,165줄 — 새 회화 + L0 220 + 본문 바뀐 1줄, 상대역 234줄은 목소리 `?`). 사용자 알림(PushNotification)은 보내지 않음(uk 전달).
  - **새 회화 110편**: 밑글을 본문으로 확정(uk 전달 사용자 「젬마를 돌리지 말고 우리걸로 그냥 써」) — 다시 읽어 42줄 고침, 검사 오류 0, `59ffb98`. 저장만(앱·서버·음성에 안 넣음). 젬마 차례·`STOP` 파일은 이제 뜻 없음.
  - **글쓴이 표시(uk 전달 사용자 「클로드로만 쓴건 표시」)**: 목록 `~/talkverse/train/written_by/tr.tsv`(c 113 · x 182 · ? 3) + 새 회화 파일의 `written_by` 칸. **앱 자료(assets)·서버 원고에는 넣지 않는다**(uk: 공개 주소로 열림) — 넣었던 것은 되돌렸고 서버도 칸 없는 판으로 다시 올림(190개, 확인함). `script_publish.py` 가 그 칸이 든 파일을 막는다(`--reput` = rev 그대로 다시 올리기).
  - 빌드 59 뒤에 넣었지만 아직 빌드 안 한 것: 이름·색칠 표시 뜻의 번역 표시(091abb4) · L0 녹음 재생(fc4ea9e) · 번역 언어 한글 독음 숨김·뜻풀이 영어 대체(39a648b).
**vi 전달 사용자 지시(12-03 저녁)**: 「다른 20개 언어로 바꾸는 빌드랑 DB파일 만들라… 메뉴는 FABLE로 바꾸는데 그 안에 내용은 Sonnet인데 나중에」 — tr 은 빌드·번역 묶음이 이미 있음. 덧넣은 것: 번역 언어에서는 한글 독음을 숨김(`KoReadingPrefs.on`·`KoReadingText`·토글 단추), 뜻풀이가 없는 언어는 영어 묶음으로 대체(`ui_lang.dart`). **어긋나는 점**: tr 화면 문구는 uk 의 앞선 지시대로 싼 모델(haiku)이 옮겼고(vi 번역 재사용 포함) 영어 뜻풀이도 haiku — 「메뉴는 Fable」로 다시 옮길지는 사용자에게 물어 둠. 다른 언어 뜻풀이는 Sonnet 으로 나중에(지금 안 함).
**MOSS(3090) 차례 대기**(uk 12-03, 차례 4번 — en → ja → it 뒤): 녹음 없는 확정 줄 221(L0 문장 220 · 회화 1). uk 「터키어 지금 시작」을 받은 뒤에만 돌리고, 끝나면 「GPU 끝 — 줄 수·시간·미달 n」. 미달 조각은 가장 나은 판(재생성 되풀이 안 함). L0 재생 코드는 넣어 둠: 서버 녹음 목록의 묶음 `l0`, 번호 = 문장 번호(`s012` → 12), 문장이 같을 때만 쓰고 아니면 기기 음성(`speakL0`, `DialogueAudio.lineAt/playAt`) — 녹음을 올릴 때 이 규격으로.
**남은 것**: 기기에서 화면 언어·새 화면 확인 · 뜻풀이 다른 언어(uk 지시 뒤) · 젬마(uk 「젬마 시작」 뒤).
- **절벽 단어표를 확정 구간으로(사용자 12-03 tr 창 「지금 바꿈」·「접미사는 따로 묶음」)**: `python3 tools/build_cliff_words.py <비공개 확정 낱말 폴더>` → `assets/data/cliff/words_tr.json`(앱·서버 원고, rev 13) + `freq/lang_es_top.csv`(도구용, 같은 내용). 구간 키 R1~R5 = L0~L4(128 · 329 · 846 · 353 · 586 학습 낱말), `x` = 「○○로 제외」 66개(표에 두고 앱 DB 에는 안 넣음), `conv` = 회화에만 나오는 말 206개. 뜻 빈칸 55개는 `data/review/write/cliff_gloss_add.tsv` 로 채움(Claude 가 씀, 검수 전). 앱은 표가 바뀌면(새 빌드·서버) 단어 DB 를 다시 채움(`SeedLoader.seedWordsIfChanged`) — 외운 낱말 기록은 낱말 글자 키라 그대로. 절벽 단어 화면: 단원에는 낱말만, 접미사 263개는 「접미사」 칩. 앱 소개 글·구간표(128/457/1,317/1,699/2,308, 누적 60·82·93·95·96%)도 바꿈. 옛 표에만 있던 53개는 학습범위 밖(회화에 나오는 것만 conv 로 남김).
- **누적 단어 포함 · 새 단어 + 문법 한 장(사용자 12-03 tr 창에서 고름)**: 회화 문장은 그 단계의 새 낱말에만 밑줄(`LemmaText.isNew`), 재생 화면 자막 칩 「누적 단어 포함」(`cum-words`)을 켜면 앞 단계 낱말에도. 편을 열면 새 단어(`EpisodeWordIntro`, 소리 자동·끄기·건너뛰기) → 문법 한 장(`EpisodeGrammarIntro`, 사항 표 `assets/data/grammar/points_tr.json` 17개 — 낱말 끝 꼴로 뽑음, 서버 원고) → 회화. 둘 다 `lib/widgets/episode_intro.dart`. 맞춤 회화는 바로 회화. 문법 사항 글은 Claude 가 씀(검수 전) · 낱말 끝 꼴로만 뽑아 잘못 걸리는 낱말은 표의 `not` 에 더한다. **기기 확인 전**(디스크 부족으로 빌드 미룸).
- **화면 언어 고르기(uk 전달 12-03, 사용자 uk 창 「다른 언어세션들도 따라서 만들어」 · NOTICES c9ea6be2·11afb18e)**: vi d0b2495 를 옮김. `lib/core/ui_lang.dart`(목록 23 = 한국어 + 번역 20 + vi + 옛 간체 zh — 사용자 tr 창 「남김」, 설정 키는 옛 `app_lang` 그대로) · `tr_text.dart`(Text 를 가려 한국어 문장을 옮김, 44개 화면에 적용) · `l10n.dart` 의 `tr()`/`trf()` 는 묶음 → 앱 안 옛 사전(en·ja·zh) → 한국어 차례 · 처음 켤 때 `UiLangSelectScreen`(embed.dart `_FirstLang`), 프로필 「언어 / Language」에서 바꿈.
  - 번역 흐름: `tools/i18n/extract_ui.py`(→ `data/i18n/ui_src.json`, 번호가 여기 차례라 **번역 에이전트가 도는 동안 다시 뽑지 말 것**) → `parts_ui.py [--missing <코드>]` → 에이전트가 `data/i18n/work/<코드>/p*.json`(지침 `data/i18n/TRANSLATE_BRIEF.md`) → `assemble_ui.py <코드> [--partial]`(검사, 원고 `data/i18n/tr/<코드>.json`) → `pack_ui.py`(→ `assets/data/i18n/`) → `script_publish.py --publish`. 영·일은 앱에 원래 있던 문구가 이긴다(되돌림 스크립트는 일회성 — 다시 모으면 `l10n_dict.dart` 값으로 덮을 것).
  - 에이전트는 **동시에 2개까지, haiku**(uk 12-03, 21개를 한꺼번에 띄워 계정 한도 429 가 남). 429 면 한 시간 뒤 끊긴 자리부터.
  - **화면 문구 21개 언어 모두 끝**(934문장, 언어마다 842~864, 서버 원고 rev 20). 새 문구가 생기면 `extract_ui.py` → `parts_ui.py --missing` → 번역 → `assemble_ui.py` → `pack_ui.py` → 올리기.
  - 사용자 tr 창(12-03): 「한국어와 비교」 칸 = 국기 빼고 「내 언어와 비교」 · 빌드는 화면 문구 번역이 끝나면 바로(디스크 30GB 미만 예외).
  - **뜻풀이 영어 끝**(6,785문장, 서버 `script/tr/i18n_content/en.json` 447KB — 앱 묶음이 아니라 고른 언어만 받음). 흐름: `extract_content.py` → `chunks_content.py [--missing <코드>]`(300개씩, 번호) → 에이전트(지침 `TRANSLATE_CONTENT_BRIEF.md`, 3조각씩 haiku) → `assemble_content.py <코드> c01 …` → `pack_content.py --upload`. 제외 낱말 뜻은 묶음에서 뺌. 안 들어간 2문장(g0094·g0126)은 색칠 표시 번호가 안 맞아 한국어로 나옴. 번역 에이전트가 짚은 원문 어긋남: d2925(bir aydır 뜻 「한 달째」인데 터키어 줄은 2주)·d2942(seneye 「내년」인데 줄은 다음 달) — 한국어 원문 확인할 것. 다른 언어 뜻풀이는 uk 지시 뒤(영어만 먼저).
  - **빌드 59**(12-03): Zealot https://apps.talkverse.uk/7cKdr/916 · PC 백업 · TestFlight 2612031732. 그 뒤 091abb4(이름 자리표·색칠 표시 뜻을 옮긴 뒤 그림)는 다음 빌드부터.
- **알파벳과 발음(사용자 tr 창 12-03 「지금 만듦」)**: 위 글자 띠 → 아래 설명(`TrSoundBody`), 입 단면 그림 `assets/images/sagittal/`(표시 없이 쓸 수 있는 세트만, 표 `trSagittal`), 예시 낱말은 L0·L1.
- **디스크 정리(12-03)**: tr `build/`·`android/.gradle`·내 DerivedData 지움(약 1.9GB). `flutter test` 는 `.dart_tool` 만 있으면 됨.
- **없음 — 아직 안 함**: 1-3 절벽 단어 빈도표(`freq/` CSV → 앱 DB 에 심음)·동사표·접사 표(코드 `tr_affixes.dart`)는 서버로 안 바뀜 · 1-4/2-12 OPI 메뉴(터키어에 넣을지 사용자에게 물음) · 1-5 주제 묶음 표(코드 `DialogueService.islandKo`) · 1-9 `scene_temp` 표시 · 2-3 L0 지도 핀 · 2-4 회화 앞 「새 단어」 · 2-5 「문법 한 장」 · 2-6 「누적 단어 포함」 · 2-7 문장 말하기 건너뛰기 · 2-13 부록 · 2-14 글자 띠·조음도(지금은 `tr_sound_sheet`) · 3-1 기본 이름이 아직 Aleks·Emma(녹음이 그렇게 읽음 — Stella 로 바꾸면 그 줄은 기기 음성).

## 2026-12-02 저녁 — 학습자 이름 Alex·Stella, 리뷰 진행 구역(uk 전달 사용자 지시, 전 언어)
- **L4 「L3 끝 + 1,200」 다시 산정(uk 12-02 밤)**: tr 은 **해당 없음** — L4 끝 2,308 은 L0·L1 을 뺀 나머지의 80% 직전으로 낸 값(+1,200 을 쓰지 않음). 사용자 tr 창 확정(12-01) 그대로.
- **학습자 이름**: 전 언어 Alex(남)·Stella(여). 한국 이름·「Kore'den geldim」 같은 출신 문장 금지. 고침: L0 「Benim adım Alex.」(원고 tsv 셋째 칸 = 손 독음, build_l0_tr 가 읽음) · 문법 lesson1 「Ben Alex'im.」「İstanbulluyum.」 · 언어감각 S1 「Okuldan geldim.」 · 학습자 이름 입력 예시 「Alex, Stella」 · 회화 프롬프트 2개(dialogue_tr.md·rewrite_grok_tr.md). 서버 원고 **rev 9**. 옛 회화 대사는 그대로(지시).
- **아티팩트 주소 바뀜**: 이 세션 계정이 바뀌어 옛 주소(5BW4fsJi…, lab 계정)를 고칠 수 없음 → **새 주소 https://claude.ai/artifact/ReMBK1rHJUJbisb6RJVup1**(slug c7924846-3b64-43a8-bdbf-e2925be937a6). 옛 주소에는 옮김 안내를 못 넣었음. 「새 회화 리뷰 진행」 구역 추가: L0 220문장 리뷰 없이 게시 · L1~L3 쓴 편 0 · 리뷰 페이지 없음 — 초안 0편.

## 2026-12-02 — 아티팩트를 베트남어 형식으로(uk 전달 사용자 지시 「베트남어와 똑같은 형식으로」)
- 「튀르키예어 절벽구간과 진행률」 https://claude.ai/artifact/5BW4fsJiKkCd1No2KgcgBD 를 vi 본보기(`~/talkverse/_shared/cliff_progress_sample_vi.html`)와 같은 틀로 다시 만듦: ①레벨 뜻·회화 목표 ②낱말 목표(회화 지금·예정) ③구간 표 + 구간별 특징 ④그래프 3개(가로 3,000위까지) ⑤낱말 목록. 회화별·단계별 표 없음. 정적 HTML(스크립트 없음).
- 만들기: 비공개 `~/talkverse/_update_kit/cliff/levels_20261201/` 에서 `python3 progress_tr.py && python3 gen_page.py <출력.html>` → 같은 주소(url)로 올림. 제외 낱말은 `exc.json`.
- **제외 66개**(순위는 그대로 두고 「○○로 제외」): 비속어 9 · 분석 찌꺼기 8 · 사람 이름 45 · 땅 이름 4 — 2,308위 안에 사전에 실린 영어 이름(john·mary …)이 남아 있던 것을 찾아 표시. 학습 낱말 L0 128 · L1 329 · L2 846 · L3 353 · L4 586 = 2,242. 이름이 더 남아 있을 수 있음(손으로 고른 목록).
- vi 와 다른 점(터키어 사정): 독음 칸 없음 · 맨 끝에 「셈에서 뺀 말」 세 묶음(사용자 「지우지 말고」 지시) · 「북부」 칸 대신 「공개·음성」.

## 2026-12-02 — L0 자주 쓰는 문장 게시(uk 전달 사용자 지시 「L0를 지금 바로 생성」·「L0는 리뷰없이 바로 게시, 음성도 바로 반영」)
- 문장 220개(Claude 작성, 스스로 한 번 훑음 — Gemini·사용자 검수 전). 원고 `data/l0/l0_tr.tsv`(터키어<TAB>한국어) → `python3 tools/build_l0_tr.py` → `assets/data/sentences/tr_l0_sentences.json`(독음 rd_tr). 서버 원고 **rev 8**(187개)에도 올림 — 문장을 고치면 build → `tools/script_publish.py --publish` 로 새 빌드 없이 반영.
- L0 학습 낱말 128개(기본형 + 접미사) 중 **128개**가 문장에 나옴(목표 95% = 122). 재는 도구 비공개 `_update_kit/cliff/levels_20261201/l0_cover.py`(zeyrek venv), 결과 `data/l0/l0_tr.tsv.cover.json`.
- 화면 `lib/screens/l0_course_screen.dart`(vi 과정이 본보기, tr 용으로 새로 씀): 하루 20문장 × 11일, 2일차부터 맨 위 누적 복습(플래시카드, 해야 「오늘 문장 마침」이 열림), 달성률·칭찬만. 홈 「토크버스 커리큘럼」 묶음에 메뉴. 무료. 열람 기록 `l0/day1~11`, 화면 목록 102개(무료 62·유료 40) 다시 냄.
- 음성: 기기 TTS(tr 은 녹음을 앱에서 안 읽음 — 추가 작업 없음). **그림: 그리지 않음 — 사용자가 tr 창에서 직접 말할 때만.**
- 확인 안 한 것: 실기기 화면·TTS 소리. Zealot·TestFlight 단독 빌드는 안 함(통합 앱은 uk 가 빌드).

## 2026-12-02 — 옛 회화 분류 + 진행률 아티팩트(uk 전달 사용자 지시 「다른 언어에도 동일방식」, NOTICES 12-02)
- **아티팩트는 한 개**(uk 12-02 「언어마다 한 개」): 「튀르키예어 절벽구간과 진행률」 https://claude.ai/artifact/5BW4fsJiKkCd1No2KgcgBD — ①레벨 뜻·회화 목표 ②낱말 목표 ③회화별 커버율 ④구간 표·끊는 법 ⑤그래프 ⑥낱말 목록. 따로 만들었던 진행률 페이지(GPWSt1z3wnBoLaG4mKVeCZ)는 맨 위에 옮김 안내만 두고 안 씀. 고칠 때: `levels_20261201/` 의 tr-cliff.html 을 scratchpad 로 가져와 같은 주소(url)로 올림.
- 옛 회화 186편(공개 70 + 초안 116)을 확정 구간(L0 ~128 · L1 ~457 · L2 ~1,317 · L3 ~1,699 · L4 ~2,308, 기본형+접미사 단위)으로 분류 — vi 「남길 기준」(그 레벨까지 90%↑ · 밖 4종↓ · 구간 낱말 L2 3종·L3 4종↑): **L1 3편(공개 2) · L2 57(18) · L3 6(3) · L4 120(47)**. L4 주제: 친구·문화 47 · 여행 21 · 일·공부 20 · 생활 17 · 연애 15.
- 낱말(학습/제외 · 그 레벨까지 만나는 수 · 어디든 나오는 수): L0 128/0 · 0 · 128 / L1 329/0 · 37 · 290 / L2 854/6 · 200 · 420 / L3 378/4 · 41 · 107 / L4 601/8 · 120 · 120. L0 「자주 쓰는 문장」이 tr 에 없어 L0 누적이 0.
- 새 회화 목표 L1 40 · L2 30 · L3 40 — **Grok 이 풀릴 때까지 대기**(쓴 것 0). 앱 화면·단어표 순위도 uk 공지 대기. 분류는 아직 회화 JSON 에 안 적음(`cliff` 칸 없음) — 분석만.
- 도구 비공개 `~/talkverse/_update_kit/cliff/levels_20261201/`: dlg_all.py(186편 쪼개기, zeyrek venv) → progress_tr.py → progress.json·tr-progress.html, 기준 낱말 cliff_words_2308.json·ranks.json.

## 2026-12-01 사용자 답(tr 창)
- R0 회화 → L1 표기: 「내가 리뷰하면 볼게」 — 지금 표기(R0·R1 → L1) 그대로 두고 리뷰 때 확인.
- 「매칭」 표현: 「언어교류앱으로」 — 언어교류앱 문구 그대로 둠(더 고치지 않음).
- 깔린 앱 문장 카드 철자(Affedersiniz): 사용자가 질문을 이해 못 함 → 쉽게 다시 설명함. 출시 전이라 시험 기기에만 해당 — 회화 데이터 번호는 올리지 않는 쪽으로 권함(답 대기, 급하지 않음).

## 2026-12-01 — 절벽구간 분석 아티팩트(uk 전달 사용자 지시, 분석만 — 앱 구간·단원·기록 키는 안 바꿈)
- 아티팩트 https://claude.ai/artifact/5BW4fsJiKkCd1No2KgcgBD (lab 계정, 비공개, 2판). **끝 순위 L0A 99 · L0B 128 · L1 457 · L2 1,317 · L3 1,699 · L4 2,308**(누적 55.0/60.0/82.0/92.8/94.6/96.4%). vi 는 89·115·413·983·1,195·1,528.
- **사용자 확정(12-01, tr 창 「2308단어면 충분하네 여기서 끊어」)**: 터키어 절벽구간 = 1~2,308위(L0A 99 · L0B 128 · L1 457 · L2 1,317 · L3 1,699 · L4 2,308, 그 뒤 「L4 밖」). 한국어 방식(5,000위)은 비교용. **앱 반영은 아직** — 단어표 순위를 이 기준(이름 빼기·`o` 넣기·뜻 없는 63개 채우기)으로 다시 내야 하고, 구간 수 5→7·단원·열람 목록·저장 키가 걸려 uk 의 전 언어 적용 공지에 맞춰 함.
- **낱말은 지우지 않는다(사용자 12-01 「삭제하지 말고 XX이유로 제외 … 나머지도 지우진 말고 학습범위 밖」)**: 아티팩트 3판 — 2,308위 안의 가르치지 않을 낱말 18개에 「제외 · 이유」(비속어 9: 앱 차단 8개 + sıçmak · 분석 찌꺼기 8: se·ün·pet·ley·er·gele·hit·şua · 땅 이름 조각 york — Claude 가 고름, 사용자 확인 전), 2,309~13,950위 「학습범위 밖」, 셈에서 뺀 말(이름 12,580 · 사전에 없는 꼴 27,549 · 낱글자 221)도 이유별 목록(`rest.json`). 앱 단어표를 다시 낼 때도 행을 없애지 말고 이유 칸으로.
- 1판(118·156·681·3,306·5,678·15,998)은 폐기 — 이름·오타·분석 안 된 꼴이 꼬리에 남아 부풀었던 값(uk 「원형으로 묶어 센다」 공지로 다시 계산).
- 2판 기준: 기본형 + 접미사 단위(앱 표와 같음), 사전에 없는 꼴·오타·외국어 1.28% · 사람·땅 이름 3.2% · 낱글자 0.06% · 분석 안 한 꼬리 2.94% 를 분자·분모에서 뺌. 남은 종류 13,950. L4 까지 2,308개 중 뜻 없는 것 63개(접미사 263개 포함).
- 공개 회화 70편(721턴, 낱말 6,030): 아는 낱말 누적 51/55/78/90/92/95%, 통째로 읽히는 줄 1/1/15/45/55/66%, 회화가 담은 구간 낱말 100/100/74/30/17/8%. L4 밖 회화 낱말 148종(lira·eyvah·simit … 앱의 「회화」 구간 단어).
- 앱 단어표와 다른 점: 앱 표(119·157·282·568, 「처음 닿는 순위」·절대 문턱)에는 이름 몇십 개가 있고 대명사 `o` 가 없음. 새 구간을 앱에 넣으려면 단어표 순위부터 다시 내야 함(공지 전까지 안 함).
- **한국어 확정안 방식 값(ko 세션 요청 — 사용자 「튀르키예랑 비교가 가장 중요」, 상위 5,000 = 100%, 55·60/55/60/60, L4 = 나머지)**: 형태소 단위 끝 96·124·433·1,178·2,231(+L4 5,000), 기본형만 107·145·607·1,577·2,711. 접사 토큰 몫 42.6%, L0 124개 중 접사 66개. ko 에 보냄(`ko_method.py`·`ko_method.json`). 어느 방식(vi 식 2,308 / ko 식 5,000)이 전 언어 기준이 될지는 사용자·uk 결정 대기.
- 도구·중간 결과는 비공개 `~/talkverse/_update_kit/cliff/levels_20261201/`(rerun2.py → dlg.py → final2.py, zeyrek 0.1.3 venv 필요). 공개 저장소에 옮기지 말 것. 12-01 공지의 언어감각 「마침 · 다음 회」 잠금 구멍은 tr 에 없음.

## 2026-12-01 — VI_STANDARD 반영(uk 전달 사용자 지시 「L0A L0B로 하고 …」)
- **§1**: 절벽 구간 R1~R5 → L0A·L0B·L1·L2·L3(`lib/core/level_labels.dart` `cliffLabel`), 회화는 R0·R1 → L1 · R2 → L2 · R3 → L3(커리큘럼 단계와 같게 — tr 은 공개 R0 14편이 있는데 새 기준엔 L0 회화가 없어서 고른 것, uk 확인 대기). 옛 이야기 키 L1 은 그대로. 내부 키·편 id·경로 그대로. 회화와 구간의 어긋남(누적 낱말 %)은 아직 재지 않음, 편 이동 없음.
- **§2·§3**: 언어감각 화면 이름 S1~S10, 무료 S5 까지(기본 5, `curriculum_tr.json` rev 4 — 서버 rev 3 과 rev 말고는 같음).
- **§4**: 열람 기록(`lib/usage_log.dart` 공용 원본 사본·`lib/services/usage.dart`), 「내 정보」 열람률, 결제 화면 스토어 제공 한 줄, 화면 목록 `tool/usage_catalog.json` 91개(무료 51·유료 40, `tools/usage_catalog_tr.py`) — 서버에 올리는 것은 uk. §5 해당 없음(앱은 기기 TTS 로 읽음), §6 해당 없음(맞춤 회화 메뉴 끔). 메뉴 지도 표(11-30 공지)는 아직 uk 에 안 보냄.

## ⏸ 세션 닫음 상태(2026-11-28 21:3x, uk 전달 — 사용자 지시 「베트남어·일본어만 남기고 언어 세션을 닫음」)
다시 열면 `~/talkverse/CHANGES.md`(전 앱 변경 기록·공지)를 먼저 읽을 것 — uk 공지는 이제 그 문서에 적힌다.
- **하던 일**: 없음(마지막 = 11-25 데이팅앱 → 언어교류앱 `2be1498`, 서버 원고 rev 7, 186개 sha 일치).
- **돌던 작업**: 없음. 음성·그림·빌드·Grok 루프 없음, PC tr 크롬(9252) 0개, 작업 `Grok-Chrome-tr-9252` 는 예약 실행 없음. 11-23 테스트 잔여 `flutter_tester` 7개는 닫으며 끔.
- **보류(사용자가 풀어야 시작)**: ① 음성 재생성 = `~/tts_work/tr/wav/qa.json` 의 ok=false 110조각 + `r0_love_a1/01_0_c.wav`(소리는 이미 맞음) ② 단어 작업(베트남어만 허용 중) — R 편 레마 `tools/add_lemmas.py --all`, 없는 레마 317개 ③ 공개 65편 밖 장면 그림 ④ Grok 전부(11-26 「그록 작업 중지」) ⑤ Gemini(베트남어 세션만) ⑥ 단독 iOS 빌드.
- **다음 할 일(막힘 없음)**: 리뷰 페이지 갱신 `python3 tools/review_html.py data/review/REVIEW_tr.html <편…>` → uk(또는 CHANGES.md)에 「REVIEW_tr 갱신」.
- **임시 파일 정리(11-29, uk 전달 사용자 지시)**: `android/.gradle`(15MB)·`ios/Pods`·`.wrangler/`·`__pycache__`·scratchpad 지움 → 약 16MB 늘어남(build/·.dart_tool/ 은 이미 없었음). `~/tts_work/tr`(141MB, 음성 원본·재생성본)은 지우지 말 것. 남은 지울 후보 = 아래 ③.
- **11-29 공지 반영**: 음성 미달 조각은 가장 나은 판을 그대로 쓰고 재생성 묶음은 닫힘(사용자) → 보류 ① 의 110조각은 할 일 아님. 다시 열리면 `~/talkverse/VI_STANDARD.md`(L 표기·언어감각 S1~S10·열람 기록·결제 문구) 확인부터.
- **커밋 안 한 변경(일부러 둠)**: ① Flutter/CocoaPods 가 만든 플랫폼 파일 13개(analysis_options.yaml·android/gradle.properties·ios·macos·linux·windows 의 xcconfig·scheme·plugin registrant, `ios/Podfile`·`Podfile.lock`·`macos/Podfile`·swiftpm 폴더) — 빌드할 때 다시 생기므로 커밋 여부는 빌드 세션이 판단 ② `data/review/write/missing_lemmas.csv` 317줄 = 위 ② 의 목록(작업 산출물, 레마 작업 때 씀) ③ `data/review/grok/out_light/`·`run.log`·`data/review/scene/`·`data/review/art/ref/`·`words_conv_tr_dropped.txt`·`.wrangler/` — 작업 부산물, **지울 후보**(out_light 는 위 「거의 그대로인 답 25편」).
- **사용자에게 물을 것**: 보류 ①~⑥ 을 언제 풀지 · 「매칭되자마자」 표현을 심사용으로 바꿀지 · 깔린 앱의 문장 카드(DB turns)는 회화 번호를 올리지 않으면 철자 고침이 안 들어감(올리면 진도 삭제) — 그대로 둘지.

## 2026-11-18 — 통합 앱 iOS 심사 준비(일본어앱 전달 `~/talkverse/ja/docs/RELAY_2026-11-18_ja_parity.md`)
- **됨 `5380cba`**: 회화 원고 서버 받기(`lib/services/script_sync.dart`, 켤 때마다 확인·15초 상한) + R0~R3 65편 앱 연결(`assets/data/dialogues/_release.json`, `tools/pick_release.py` — R0 14·R1 21·R2 17·R3 13), L1 은 R 급 뒤. 도구 `tools/script_publish.py`·`turn_lock.py`(기준표 `data/review/turn_lock_tr.json` 181편). 기준표 `assets/data/script_rev.json` rev 1.
- **막힘**: 서버 첫 업로드(R2 `talkverse-art/script/tr/index.json`)가 세션 권한 정책에 막힘 → 사용자 허용 또는 직접: `python3 -c "import sys,json;sys.path.insert(0,'tools');import script_publish as s;b=json.load(open(s.BASE));s.put_index(b['rev'],b['files'])"`. 그전까지 앱은 앱 안 원고로 돈다.
- **회화 원칙(uk 11-18)**: Claude 는 초안까지, 대사는 Grok(빠른 모드)이 전부 새로 쓰고 그대로 붙여 넣기. Grok 답 3편(r0_love_a1·r0_culture_a1·r2_culture_b1) 그대로 반영 `b39fd55` → 앱의 Claude 문장 67편(R0~R3 62 + L1 5) — uk 에 보고함, 다시 쓸지는 사용자 결정. **Grok 순서 5번(62편)** — uk 의 「tr 시작」을 받은 뒤에만, PC 크롬 9252·빠른 모드. r0_love_a1 시험 음성은 새 대사와 안 맞음(음성을 다시 만들어야 함).
- **Grok 62편 끝(11-19 02:00) `134fded`**: 앱 R0~R3 65편 전부 Grok 대사(빠른 모드, 뼈대만 보냄, 길이 초과 6편은 Grok 재작성). 검사 오류 0·경고 21, 음성 계획 65편 갱신 → 음성은 새로 만들어야 함. 남은 Claude 문장 = L1 5편. uk 에 「Grok 끝」 보고함. 나머지 116편은 uk 에 순서 받고.
- **메모 칸 정리(uk 11-19 알림)**: 구성 표시 13줄 지움(「반전:」 3 + 「— 반전…」 10, 낱말 풀이는 남김) `478f3a3`·`730da50`·`309211e`, 가져오기 도구가 표시를 거르고 칸 수 틀린 편은 건너뜀 `7c2df16`·`13fb652`.
- **11-19 됨**: 회화 `{name}` → 이름 없으면 음성과 같은 기본 이름(남 Aleks·여 Emma, 뜻 칸 조사 맞춤, 기기 음성도 읽음) `6154c92` · 단어 퀴즈 복습(철자 = ı/i·ş/s·ç/c·ğ/g·ö/o·ü/u 바꾼 오답 + 뜻, 주제별 단어 화면 위 버튼) `1ecade7` · 언어감각 익히기 L1~L10(외울 대화 10줄 + 참고, 화면 = hu 판, 원고 `tools/sense_course_tr.py`, 영상 칸 비움, `video_player` 추가, 서버 받기 대상) `2be9bab` · CI Flutter 3.47.7 고정(11-18부터 APK 빌드 실패하던 것) `51002e2`.
- **언어감각 대화 100줄은 Claude 문장**(hu 와 같은 처지) — Grok 으로 다시 쓸지는 사용자 결정, uk 에 보고.
- **11-23 심사 수정·이용권** `8a6905c`·`4f6b512`: 무료 = 커리큘럼 1단계·회화 R0·R1(+L1)·문법 1~2스텝·언어감각 1급, 나머지 자물쇠 → 결제(서버 커리큘럼 rev 2 free·freeSteps·freeSenseLevels, `Entitlement.allow`). 결제 화면 스토어 가격만·실패 시 다시 시도, `tr_entitlement_v1`+`all_entitlement_v1`, 시작 복원은 안드로이드만. 회화 JSON 작업 기록(review)은 `data/review/dialogue_review.json` 으로 옮기고 서버 원고 rev 5(`901a3b6`). 비속어 8개 단어표 제외(db 11). 로그인 버튼 = 서버 /providers 만. 빌드: **단독 iOS 는 uk 지시로 당분간 멈춤(디스크)** — 안드로이드는 CI APK 를 받아 Zealot 44(https://apps.talkverse.uk/7cKdr/683, 로컬 빌드 없이). M6 디스크 4.5GB(11-23 오후).
- **11-23 커리큘럼 §12** `3e341a8`: 1~5단계 서버 `GET talkverse.uk/api/curriculum/tr`(배포 전 404 → 묶음 `assets/curriculum_tr.json` 1~3단계), pick·pass·daily·title·desc 도 JSON. 회화 단어 240개 합침 `96e0761`(region=conv 251개, db 10). 빌드 Zealot 41(https://apps.talkverse.uk/7cKdr/668) · TestFlight 2611231306. R 편 레마는 아직 안 넣음(이름·활용형 19개는 단어장 밖 — `add_lemmas.py --all` 전에 lemma_surface_fix 정리).
- **11-23 Grok 2차 끝** `40b8a00`: 길이 초과 7편 + L1 5편 Grok 판(A={name}), 회화 검사 오류 0, 서버 원고 rev 4(`e48f093`). L1 도 서버 원고로 받음. 단어 db 9·turns 2(baklava·metro). R 편 레마는 `add_lemmas.py --all` 때만 — 단어장 밖 320개라 지금은 안 넣음(목록 data/review/write/missing_lemmas.csv, uk 에 넘길 것). zeyrek 은 스크래치 venv 에 설치했었음(지워질 수 있음).
- **11-23 문법 서버 받기** `163cfdc`: 스텝 목록 `grammar/steps.json`(15칸) 그대로 그림, 내용 `lessonN.json` 은 서버 판 우선, 빈 스텝·서버 목록에서 빠진 스텝 숨김. 서버 원고 rev 3(`fd3206b`). 빌드 Zealot 37(https://apps.talkverse.uk/7cKdr/645) · TestFlight 2611222338. M6 디스크 규칙(uk): iOS 빌드는 한 번에 한 세션, 시작 전 `df -h`(10GB↑)·`pgrep -x xcodebuild`, 올린 뒤 build/ 바로 삭제.
- **11-22 사용자 「업로드 허용」 → 서버 게시 끝**: 원고 R2 `script/tr` rev 2(`bacfd23`, 초안 116편 Grok 대사 — 공개 65편은 그대로) · 장면 컷 12장 R2·D1(`b6951dc`, `tools/scene_upload.py`, manifest 확인). 같은 날 토크버스 커리큘럼 메뉴(`1d3f262` → 일본어 기준 맞춤 `ac3890c`, 홈 맨 위, 저장 `tr_curriculum_v1`) · AI 회화 작성 화면(`9416885`, `kCustomScriptLive=false` 숨김, 서버 `/api/script/tr`). 빌드: Zealot 35(https://apps.talkverse.uk/7cKdr/625, PC 백업) · TestFlight 2611222226.
- **11-22 심사 대비 빌드**: 빈 급·「영상 준비 중」 숨김 `8ca5da9` → Zealot 빌드 31(https://apps.talkverse.uk/7cKdr/566, SHA-1 확인, PC 백업) · TestFlight 2611221840(IPA PC 백업). 3090 순서(사용자 11-22): 짐프리 → 문법 → 음성 — 음성 시작 판정(uk 11-23): ① 앞 세션 「GPU 끝」 또는 uk 「tr 지금 시작」 + ② PC D:\tts_test\job\job.log·moss_jobs.json 수정 시각이 5분 넘게 멈춤 — 둘 다일 때만. nvidia-smi 사용량만으로 판단 금지(묶음 사이 576MiB 로 비어 보임). 「3090 8GB 아래」 조건은 시작 신호 뒤에만.
- **「데이팅앱」 → 「언어교류앱」(사용자 11-25 낮, uk 전달)**: 회화 `r0_love_c1`(미공개 초안) scene·goal 2곳, 검수 기록·프롬프트 6곳. 서버 원고 **rev 7**. 터키어 대사엔 앱을 가리키는 말 없음(0줄). 「매칭되자마자」는 그대로 둠. 찾는 법: BSD grep 은 한글 정규식에서 빈 결과를 낸 적이 있음 → 파이썬으로 찾을 것. 서버 index 에 있는데 R2 에 없던 `_release.json`·`sense_course.json` 2개도 올림(옛 11-18~19 빌드는 이 때문에 원고 갱신이 통째로 안 됐을 수 있음). **앱 안 문장 카드 등 DB 턴은 서버 원고로 안 바뀜** — 묶음의 turns 번호가 올라가야(진도가 지워져 안 올림).
- **Grok 작업 전부 중지(사용자 11-26 「모든세션전달 그록 작업 중지」, uk 전달)**: 그림·회화 모두 새로 보내지 않음, 다시 시작은 사용자가 말할 때만. 01:37 확인 — tr 의 Grok 루프·대기열·터널 없음, PC 9252 크롬 0개, 작업 `Grok-Chrome-tr-9252` 는 남아 있으나 예약 실행 없음(마지막 실행 11-24 23:27).
- **Grok 금지(사용자 11-25 낮, uk 전달)**: Grok 은 짐프리·문법·베트남어·uk 만 — tr 은 Grok 크롬(PC 9252)을 켜지 않음, 언어별 자리 배정도 당분간 없음. 풀리면 uk 가 알림. (받은 때 tr 크롬·터널은 이미 꺼져 있었음.)
- **단어 작업 멈춤(사용자 11-25 낮, uk 전달)**: 첫 출시 언어가 베트남어로 바뀜(통합 앱) — 베트남어 말고는 단어 목록 새로 쓰기·늘리기·단어 그림 요청을 안 함, 풀리면 uk 가 알림. tr 은 그때 하던 단어 작업 없음. 미뤄 둔 것 = 회화 레마 넣기(`tools/add_lemmas.py --all`, 없는 레마 317·빠진 이름/형태 19 처리 뒤) — 이것도 풀릴 때까지 안 함.
- **Gemini 금지(사용자 11-25 낮, uk 전달)**: Gemini 는 베트남어 세션만 — M4 9226·9227 크롬과 그 터널은 베트남어 세션 전용이라 tr 은 쓰지도 끄지도 않음(uk 12-02 「크롬은 세션마다 자기 것만」: 자기 포트·자기 프로필만, 쿠키 복사 금지, 터널은 내가 연 pid 만 끔). tr 은 검수 요청·창 열기 안 함, 풀리면 uk 가 알림. tr 에 Gemini 를 기다리는 일 없음(밀린 편 0).
- **회화 그림 규칙(사용자 11-25 아침, uk 전달)**: 회화 장면 그림은 공개 65편 것만. 65편 밖은 단어 그림이 끝날 때까지 그리지도 발주하지도 않음(이 세션은 그때 그리던 것 없음).
- **Grok 한 줄 고침(11-24 23:4x, uk 「tr Grok 차례」)**: `r0_love_a1` 턴 1 「Afedersiniz」 → 「Affedersiniz」(Grok 답 `data/review/grok/out_fix/r0_love_a1_t1.md`, PC 9252 빠른, 크롬·터널 끔). 회화·음성 계획 반영, 검사 오류 0, 서버 원고 **rev 6**. **음성 보류(사용자 11-24 23:4x 「음성작업 하던거 하고 멈춰줘」)** — 새 음성 작업 시작 안 함. 다시 열릴 때 재생성 목록: ① `r0_love_a1/01_0_c.wav`(대사 철자 바뀜 — 지금 조각은 받아쓰기로 「Affedersiniz. Burası boş mu?」라 소리는 맞음) ② 받아쓰기 불합격 110조각(`~/tts_work/tr/wav/qa.json` ok=false). 앱은 아직 회화 음성을 읽지 않음(lib 에 audio 매니페스트 연결 없음 — 전 줄 기기 TTS) → 음성 목록에서 뺄 것 없음, D1 `audio_lines` 의 그 줄 text 칸만 옛 철자.
- **음성 정정(11-24 22:4x)**: 아래 「세 번 재생성 뒤 가장 나은 판」은 틀림 — run_all 이 마지막 재생성본(t3, 127조각 전부)을 검사하지 않고 묶었음(fr 이 알려 줌). 진행기에 묶기 전 검사 추가, t3 다시 채점 → 19조각 바뀜·불합격 127→110(sim 0 91·0.5~0.9 19), 바뀐 16편 + r0_love_a1 = 17편 다시 올림(22:5x, 전부 OK; 처음엔 wrangler 4.168.0 문제로 실패 → pack.py 4.167.0 고정). 따로 `r0_love_a1` 첫 줄은 11-08 시험 조각(옛 대사 「Pardon…」)이 남아 올라가 있었음 → 맞는 t1 로 바꿔 다시 올림. PC `out/tr` 의 11-08 파일은 이 편 13+재생성 4개뿐. 대사 「Afedersiniz」(r0_love_a1 첫 줄)는 맞춤법이 「Affedersiniz」 — 65편·미공개 초안 통틀어 이 1편 1곳뿐, uk 가 Grok 차례를 주면 Grok 이 고침(그때까지 그대로).
- **음성 65편 끝(11-24 18:55)**: 14:46 재개 → 65편 전부 mp4·R2·D1 올림(실패 0), fr 에 「GPU 끝」. 조각 1,146 중 받아쓰기 불합격 127(세 번 재생성 뒤 가장 나은 판 사용, qa.json ok=false): 앞뒤 낱말 불일치 99·길이 6·비슷함 0.5~0.9 22. 앞뒤 낱말은 받아쓰기 쪽 오류(이름·짧은 말)일 수 있음 → 귀로 확인할 후보(`~/tts_work/tr/wav/qa.json` ok=false). 리뷰 페이지 `tools/review_html.py` 갱신은 아직.
- **음성 진행 상태(11-24 14:1x)**: 12:43 첫 실행은 PC 에 참고 음성이 없어 65편 전부 실패(업로드 0) → `run_all.py` 에 참고 음성 단계 추가 `2733c7c`, 실패 qa 는 `~/tts_work/tr/wav/qa.json.fail_20261124`. 13:57 재시작 → 14:0x 짐프리 시험으로 진행기 멈춤(2060 참고 음성 179개 job 은 그대로 끝냄). **사용자 「튀르키예 좀 있다가 하자 짐프리부터 돌려」 — 문법 세션 「재개하세요」로는 재개하지 말고 uk 「tr 지금 시작」 뒤에만** `$TMPDIR/tts_venv/bin/python tools/tts/run_all.py ~/tts_work/tr`(venv = python3.12 + mlx-whisper, 11-24 다시 만듦). 이미 만든 참고 음성은 PC 가 건너뜀.
- **음성 시간 규칙 바뀜(uk 11-23 19:1x, 사용자 「지금돌려 가능하면」)**: 새벽 고정 아님 — 앞 차례 「GPU 끝」(또는 uk 「tr 지금 시작」) + PC job.log·moss_jobs.json 5분 넘게 그대로면 시간 상관없이 바로 시작. 순서 pt → ar → it → en → **tr** → fr …, 문법 세션이 「비워 주세요」 하면 묶음 경계에서 멈춤. 끝나면 「GPU 끝」을 uk 와 fr 에. 이 세션은 새벽 실행기를 둔 적 없음(확인함).
- **(옛 배정, 끝남) 음성 65편**: 분량 턴 681·조각 801(남·여 학습자판 약 1,200 클립)·약 31분, 예상 4~5시간 — 못 끝내면 이어받기(나머지 11-29). 끝나면 「GPU 끝」을 uk 와 프랑스어앱에 같이. - **11-22 Grok 116편 끝 `943e512`**(uk 순서 4번, PC 9252 빠른, 크롬 끔): 초안 181편 전부 Grok 대사. 앱 공개 65편(`_release.json`)은 안 바뀜 — 116편은 미공개 초안. 풀이 칸만 빠진 4칸 줄도 받게 `grok_apply.py` 고침(19편). 검사 오류 17(전부 미공개): 풀이 빈 턴 8, 길이 초과 9턴(r1_friends_b1·r1_life_b1·r1_life_b4·r1_travel_b3·r3_love_b6·r3_study_b5) — 공개하려면 그 6편 Grok 재작성.
- **스스로 고른 것(11-22 사용자 「막힌거 각자 판단대로 일단 완료」, uk 전달)**: 언어감각 대화 100줄은 Claude 문장 그대로(zh·ko·ja·en·es 와 같게). 공개 편 수는 65편 유지(30% 기준 충족·새 편은 음성이 없어서). L1 5편은 Claude 문장 그대로 두고, 길이 초과 6편 고칠 때 Grok 자리를 받으면 같이.
- **장면 컷 12장 끝(11-19, uk 「tr 그림 시작」)**: r0_culture_a1·r0_love_a1·r0_travel_a1 각 4컷(남 학습자판), 그림 저장소 `b6e198d58`(`~/talkverse/tr-art` sparse, `talkverse_art/scene/tr/`). 도구 `tools/grok/grok_scene_tr.py`(PC 9252 「빠른」, 요청마다 새 방, 요청당 1컷, 시트 PC `D:\grok_att\tr\chars_tr_v1.jpg`), `tools/grok/grok_send.py`(PC 경로 첨부). 빈 답 1번은 자동 재시도로 받음. 한도 경고 없음. R2·D1 게시(`art/tr/scene/manifest`)는 사용자 허용 대기 — uk 는 대신 안 올림. r0_travel_a1 조연(승무원)은 컷마다 얼굴이 조금 다름.
- **남은 것**: 장면 컷 10장(위) · 단어 3단계는 외래어 목록이 없어 안 함(퀴즈만) · 장면 설명 「A」→이름은 tr 원고에 A 가 없어 안 함 · uk 에 커밋·패키지(`turkish_universe`)·새 의존성(`video_player`)·새 에셋(`script_rev.json`)·rev 보고.

## 2026-11-10 새벽 — 정리 후 대기(사용자 지시 "m6 꽉찼네 … 세션 닫아줘")
- **Grok 재작성 진행 3/181** (r0_love_a1·r2_culture_b1·r0_culture_a1, `data/review/grok/out/`, 아직 JSON 에 반영 안 함). PC 크롬 9252(작업 스케줄러 `Grok-Chrome-tr-9252`, 프로필 `D:\chrome-grok-tr`), 모델 전문가. Grok 주간 한도 → **11/16 초기화 뒤** 이어서 `zsh tools/grok/grok_rewrite_all.sh`(10편씩 방, 3분 넘으면 생성 중지). 터널: M4 `ssh -fN -L 9252:127.0.0.1:9252 Administrator@100.127.143.37` + `grok_cookie_sync.py 9231 9252`, M6 `ssh -fN -L 9252:127.0.0.1:9252 pc`.
- **방식**: 원고(`tools/grok/grok_src.py --blind`)는 터키어 칸을 `?` 로 비우고 한국어 뜻·감정만 보낸다 — 터키어를 보여 주면 Grok 이 문장을 거의 그대로 둔다(규칙을 세게 써도 같음, 11-10 확인). 사용자 지시 "좀더 일상대화처럼". 첫 시도의 거의 그대로인 답 25편은 `data/review/grok/out_light/`(커밋 안 함, 지울 후보).
- 재개 전 확인(허브 공지 `~/logs/rc/RELAY_grok_20261109.md`): 전문가 모델·3분 중지는 반영됨. **프롬프트 최소화**(규칙은 방 첫 메시지에 한 번, 그 뒤엔 파일 이름 한 줄)는 `grok_rewrite_all.sh` 가 따르는지 확인할 것.
- 다 받으면: `python3 tools/grok/grok_apply.py`(검사) → `--write` → `tools/check_dialogues.py` → `tools/tts/plan_from_dialogue.py` → 리뷰 페이지 → uk 알림. 계획의 m/f 손글 본문은 새 대사와 안 맞을 수 있음 — 음성 전에 확인.
- **D1 업로드 못 함**: 사용자 지시 "모든 자산 db 에 올려줘" — 이 세션 자산 중 DB 표가 있는 것은 시험 음성 r0_love_a1 16줄(R2 에는 이미 있음)뿐. D1 `audio_lines` 넣기(`wrangler d1 execute talkverse-db`)가 세션 권한 정책([Modify Shared Resources])에 막혔다 → 사용자가 허용하거나 직접 실행. SQL 은 `audio_tr.json` + `ttslib.turns()` 로 만든다(pack.py 의 D1 단계와 같은 문장). 회화·문장·단어표는 D1 표가 없다. 장면 컷 없음.
- 정리: build/·.dart_tool/·android/.gradle·ios/Pods·whisper venv(`$TMPDIR/tts_venv`, 다시 만들어야 함) 삭제 ≈ 6.9GB.

## 상태 한눈에

| 항목 | 상태 |
|---|---|
| 최신 커밋 | `6e94b4e` (master = origin) — 가격 확정 d055e84(uk 작성) · 스토어 차별화 문서 a1fc037 · 통합 앱 연결점 6e94b4e |
| Android | Zealot 빌드 20 https://apps.talkverse.uk/7cKdr/421 (서명·versionCode 20 확인) · CI 릴리스 20 · APK PC 백업 완료 |
| iOS | TestFlight 빌드 `2611091215`(커밋 6e94b4e) 업로드 성공 · applesignin 들어감 · IPA PC 백업 완료 |
| 캐릭터 시안 | 통과 2026-11-03 → `CHARACTERS.md`, `data/review/art/chars_tr_v1.jpg` (그림 저장소 `talkverse_art/chars/tr_sheet.jpg`) |
| UX 시안 | 글 `data/review/uxui/sian_tr_01.md` + 그림 `sian_tr_01.jpg` · 사용자 "몽골어 접사 UX 받아서 빌드해"로 진행 |
| 회화 작성 | **제한 해제(11-07)** — Claude 초안 181편 `c9dca1d`(R0 28·R1 55·R2 56·R3 42, 턴 1,981, 카오스 37%), 앱 미연결. 다음 = 음성 → 리뷰 페이지, Grok 재작성(한도로 11/10 이후) |
| 절벽 구간 | **일본어 방식(사용자 결정 11-03): 기본형 + 접미사 각각 토큰 — R1 119 · R2 157 · R3 282 · R4 568**, 상위 2,500 = 91.1% · 앱 목록 568개(`704d0e9`, 시드 `words_seeded_v5`) · 그림 저장소 `tr.csv` 2,300개(`4236128`, 579~ R5) · 방법 비공개 메모 `~/talkverse/_update_kit/cliff/tr_stem_cliff.md` v3. 어간 값 156·219·438·1,034 와 1,525 는 폐기 |
| 단어 그림 | `art/tr/manifest` 420개(공유 그림) · 새 그림 233 + 음식 50 은 uk 세션 대기열 |

## 만든 것(앱)

- **아이패드 두 화면**(일본어앱 구조): 레일 + 왼쪽 탭 칸 + 오른쪽 칸(`openPane`), 폰은 하단 탭. 짧은 변 600+ 만 회전.
- **회화 리더**(시안 02): 좌 스크립트·우 장면 컷(말풍선)·하단 재생/속도/자막, 편 끝 연출, 그림 카드. `lib/services/dialogue_service.dart` 가 L1.json 을 바꾸지 않고 읽는다(A Minjun 남 · B Elif 여 — 목소리는 데이터 성별).
- **어순 맞대기 칸**(몽골어앱 UX 시안 01): 낱말 칩 + 모음조화 점(뒷모음 청록·앞모음 분홍 × 원순 동그라미·평순 네모).
- **접사**(몽골어앱 아이디어 5개, 사용자 지시 2026-11-03): `lib/data/tr_affixes.dart` 접사 22개 + 자동 분석(사슬 최대 4개, 아포스트로피 뒤 접사, 소유/인칭 -im 구분, 통째 낱말 제외 목록) ·
  리더 칸에 어간 + 종류별 색 접사 블록·조사 테두리 · 접사 설명 시트(모음조화 고르기 연출·앱 안 예문) · 접사 카드 · 홈 「접사」 → 접사 사전. 「자동 분석 — 틀릴 수 있어요」 표시.
  데이터에 `align`·`morph` 를 넣으면(회화 작업 때) 자동 분석 대신 그 값을 쓴다.
- **성과 데스크**(「나」 성과: 편 완주·핵심 표현), 프로필 **학습자 이름·성별**.
- **Talkverse ID 로그인(선택)·평생 이용권**: client `tr`, 딥링크 `talkverse.tr://auth`, 상품 iOS `com.talkverse.turkishUniverse.lifetime` / Android `lang_tr`. 지금은 아무것도 잠그지 않는다.
- 빈도 단어: 일본어 방식(기본형 + 접미사 각각 토큰) R1~R4 568개(`assets/data/freq/lang_es_top.csv`, 시드 키 `words_seeded_v5` — 넣기 전에 비움). 접미사는 「-들(복수)」처럼 기능 이름으로 뜻. 방법 메모는 비공개 `~/talkverse/_update_kit/cliff/tr_stem_cliff.md` v3.
- **문장 레마 ↔ 단어장**(§5-1): 턴 `lemmas` + `lib/widgets/lemma_chips.dart`(리더 캡션·카드 뒷면, 누르면 단어 시트, 단어장에 없으면 회색). 다시 만들기 `tools/add_lemmas.py`(zeyrek·punkt 필요). 분석기 오답은 `tools/lemma_fix.json`(레마)·`tools/lemma_surface_fix.json`(표면형, null = 뺌) 로 고친다 — **새 회화를 넣으면 레마 표를 사람 눈으로 점검**(11-06 `ama`→맹인, `sola`→시들다 같은 오답이 있었다). uk 세션이 뜻을 채운 21개는 `lang_es_top.csv` 끝에 `region=conv` 로 합침(`version.json` db 7) — 빈도 목록·진행 숫자(568)에는 안 들어가고 시트에 순위도 안 보인다. 지금 레마 96개 전부 연결, 없는 레마 0.
- **콘텐츠 동기화**: `assets/data/version.json`(`db`·`turns`) + `lib/services/content_sync.dart`·`lib/screens/sync_screen.dart`. `db` 가 바뀌면 단어·동사만 다시 넣고, 턴은 `turns_version` 을 따로 둬 진행 기록을 지운다거나 하지 않는다(일본어앱과 다른 점, 일부러).
- **리더**: 말풍선 없는 `SceneCut` + 문장 띠, 카드 앞면 = 한국어 → 터키어로 말하기, 학습자 이름 묻기(`{name}` 있을 때만, 지금 데이터엔 없음), 여성 학습자는 `_f` 컷 우선(컷이 오면 동작). 아이패드 세로에서 어순 칸은 컷 칸 밖에 둔다.
- 폰 리더(일본어앱 `c558734`): 그림 3:2 고정, 캡션만 스크롤, 칩 한 줄 가로 스크롤. `integration_test/phone_layout_test.dart` 는 아이패드 시뮬레이터에서 크기만 폰으로 줄여 넘침을 본다(사진은 검게 나옴 — 모양은 실기기로 확인).
- 확인: `flutter analyze` 0 · `flutter test` 4 통과 · 폰 크기 넘침 0 · 아이패드 스크린샷 14장 넘침 0(`integration_test/dialogue_pane_test.dart`, `python3 tools/pane_shots.py <UDID> <폴더>`).

## 2026-11-07 개편 메모

- 단어표 2,000위(R5 569-2000) + 회화 단어 9개, db 8. 2,000위 누적 약 90%는 추정 포함(14어 빈도 추정). R5 에 외국 이름 약 24개(jack 등)가 빈도 그대로 남아 있다.
- 탭 = 홈·진행·프로필(학습 탭 삭제). 프로필에서 앱 업데이트 타일을 뺐다(옛 CLAUDE.md 의 「앱 업데이트」 타일 설명은 낡아서 옮기지 않음).
- 검증: `flutter test` 13개 통과(폭 300·390·900, 글자 1.2배), analyze 0, 호스트 렌더링으로 화면 확인. 시뮬레이터 실행은 못 함 — Xcode 27.2 로 오른 뒤 `simctl` 이 `xcodebuild -runFirstLaunch` 에서 멈춘다. `integration_test` 수정분은 미실행.

## 2026-11-07 회화 초안·음성 메모

- 규칙 `tools/prompts/dialogue_tr.md`, 검사 `tools/check_dialogues.py [--fix-rd] [--stats]`, 독음 `tools/rd_tr.py`, 표현 풀 `data/expressions/top_expressions.csv`(135개, 121개 사용).
- 어휘: 회화 상한을 R1 ≤568·R2 ≤1,000·R3 ≤2,000 으로 잡았지만 편당 2개는 못 지켰다. 분석기 측정(오분석 잡음 포함) 상한 밖 내용어 R1 31.5%·R2 23.8%·R3 12.5%. 주로 çay·kedi·teyze·hoca·소재 명사. 단어장에 없는 낱말도 많아 Grok 뒤 `add_lemmas` 를 새 구조에 맞춰 돌려 missing_lemmas 를 uk 에 넘긴다(지금 `add_lemmas.py` 는 L*.json 만 읽음).
- 음성: `tools/tts`, `data/tts`(voices 23·감정 16·계획 181편, 조각 3,444), PC `out/ref_tr`·`out/tr`, 작업 폴더 `~/tts_work/tr`. uk 의 "지금 시작" 뒤에만 PC 사용, 끝나면 "GPU 끝" → `tools/review_html.py data/review/REVIEW_tr.html …` → "REVIEW_tr 갱신". 받아쓰기는 mlx-whisper venv 필요(맥 scratch venv).
- **사용자 결정(11-07): Grok 전 음성은 예시 1편(`r0_love_a1`)만. 전편 음성은 Grok 재작성 뒤.**
- 시험 음성(11-08): `r0_love_a1` 16줄 30초, 13조각 받아쓰기 1.0, 재생성 3조각, 긴 쉼 없음(4파일 표본), 속도 기준 13.2 글자/초. R2 에만 올림(`--no-db`, D1 줄 없음). 도구 `tools/tts/trial.py`, venv `$TMPDIR/tts_venv`. 귀로 듣는 확인은 사용자 몫. 리뷰 `data/review/REVIEW_tr.html`.
- 앱 연결(남은 것): pubspec 에 R*/주제 폴더, DialogueService·seed 새 구조, `content_sync` 음성 매니페스트, `dialogue_audio.dart`.
- 원어민 확인 줄: r1_friends_b2 t4(Şeş beş) · r2_friends_b6 t11 · r2_friends_b7 t11 · r3_friends_b5 t6 · r2_life_b4 t5(kesin 말장난) · r1_love_b3 t8 · r2_love_b5 t7 · r3_love_b1 t10 · r2_travel_b4 t11 · r2_travel_b1 t6 · r3_travel_b1 t2 · r2_study_b1 t4 · r2_study_b6 t12 · r3_work_b4 t12 · r3_study_b3 t1(Bursa 말장난) · r1_culture_b5 t7 · r3_culture_b3 t13 · r2_culture_b6 t5(지어낸 가사, 실존 곡과 겹침 미확인). R0 로 옮겨진 편은 id 앞이 r0_ 일 수 있다.

- (해결됨 11-08 16시, CoreSimulator 1174.21) **iOS 빌드 중지(11-08, M6 허브 지시 `~/logs/rc/RELAY_xcode_20261107.md`)**: Xcode 27.2 ↔ CoreSimulator 1174.9.2. CoreSimulator CFBundleVersion 이 1174.21 이상이 될 때까지 iOS 빌드·`flutter devices`·`simctl`·시뮬레이터 금지, 사용자에게 sudo 요청 금지(허브 처리). 안드로이드는 계속.

- 11-08 알파벳과 발음(기초 첫 줄, `alphabet_screen.dart`·`tr_phonetics.dart`·`tr_sound_sheet.dart`). 조음 그림은 임시(출시 전 Grok 그림, 출처 표기 없음 — 사용자 지시). 절벽 단어 그림은 낱말로만 찾음. 시뮬레이터 테스트 아이패드·폰 통과, 넘침 0.

## 사용자 결정·할 일

1. **평생 이용권이 여는 범위**(R2 이상 잠금 / 회화 전체 잠금 / 당분간 없음) — 아무것도 잠그지 않는 인앱 구입은 App Store 심사에서 거절될 수 있다.
2. Sign in with Apple: IPA 에는 `applesignin` 이 들어갔다(`tools/ios_release.sh` 재서명 단계). 실제 기기 로그인은 아직 안 해 봄 — 안 되면 개발자 포털 App ID `com.talkverse.turkishUniverse` 에서 켜졌는지 확인.
3. 스토어 인앱 상품 등록(iOS·Play), TestFlight 내부 그룹에 본인.
4. Zealot 의 잘못 올라간 항목 https://apps.talkverse.uk/7cKdr/212 (옛 빌드 9 를 다시 올림 — 빌드 실패 뒤 스크립트가 멈추지 않았던 탓) — 지울지 결정(testflight 세션 담당).
5. 템플릿 잔재(「PRINCIPIANTE 1」·진행 화면 「Poco a poco…」·프로필 「Día 1」)와 L→R 재태깅은 콘텐츠 손질이라 콘텐츠 금지가 풀린 뒤. 「성·수」 메뉴는 11-07 개편으로 빠졌고, 「¡Hola!」는 11-07 커밋에서 「Merhaba!」로 바꿨다(원래 미뤄 둔 항목 — 사용자에게 보고함).

## 다음 할 일(세션)

**2026-11-09 추가(사용자 재요청, uk 전달):**
- 출시는 Talkverse 통합 앱 하나(com.talkverse.app). 이 저장소는 패키지 `turkish_universe` — `lib/embed.dart`(embedInit/embedApp), 저장 접두 `tr_`(설정 키·Application Support/tr·DB `tr_turkish_universe`, 단독 앱은 옛 이름을 한 번 옮김), 콜백 스킴 `talkverse.tr://auth`(통합 앱이면 clientId talkverse). 통합 앱 쪽 연결은 uk 가 한다(직접 고치지 말 것).
- 가격 = `~/talkverse/PRICING.md`, 상품 ID lang_tr_1m·3m·1y·life·all_1y·all_life. 스토어 문안·4.3 심사 메모·스크린샷 순서 = `docs/STORE_PRODUCTS.md`. 잠근 기능은 아직 없음(사용자 결정 대기).
- ⚠ 저장 이름이 바뀌어 첫 실행 때 옛 설정·DB 를 옮긴다 — 폰에서 학습 기록이 이어지는지 확인 필요(빌드 20).

**2026-11-08 세션 종료 시점(허브 지시로 종료) — 이어받을 것:**
1. **굴절어 전략**(`~/talkverse/INFLECTED_LANG_STRATEGY.md`) — 맞지 않는 4항목을 사용자에게 알리고 답 대기 중: B15(이미 181편 씀 → 앱 미연결 초안으로 보존), A4(siz 장면 R0·R1 → 그래머2 로 이동), B3(R1 119위는 접미사 위주 → 회화 상한 568), A8·A9(성 없음 → 성별판 불필요, morph_tags 는 격·수·소유·인칭·시제, zeyrek). 답을 받은 뒤에만 착수.
2. **Grok 재작성** — 11-09 13:30 재개(사용자 지시). **Grok 은 자기 크롬으로 직접(한자 세션 대행 중단, `~/logs/rc/RELAY_grok_20261109.md`)**: 자기 포트(`~/talkverse/GROK_CHROME_PORTS.md`)로 크롬을 켜고 M4 에서 `/usr/bin/python3 ~/talkverse-uk/tools/grok_cookie_sync.py 9231 <내 포트>`(ssh macmini4), 도구는 M6 `~/Hanja/tools/grok_req.py`·`grok_cdp.py` 를 복사. uk 의 방은 건드리지 말 것. 장면 컷도 같은 방식. **모델은 「전문가」(11-09 사용자 지시)** — 방을 열 때 `/usr/bin/python3 ~/talkverse-uk/tools/grok_mode.py <포트>`(M4, 확인만 --check). **프롬프트 최소화(11-09 사용자 지시)**: 규칙은 문서 한 번, 방 첫 메시지에 「파일 이름 한 줄만 보낸다」 약속, 이후 한 줄만 — `tools/prompts/dialogue_tr.md` 끝. zh `tools/prompts/rewrite_grok.md`·`rewrite_request.py` 를 복사해 편 1개씩 새 대화방, 「모든 줄 새로」. 재작성본에도 턴 `emotion`·`segs` 를 넣는다(지금 `data/tts/plan/` 계획에서 옮겨 넣을 수 있음).
3. **음성** — 전편은 Grok 재작성 뒤(사용자 결정). uk 의 "지금 시작" 뒤 `$TMPDIR/tts_venv/bin/python tools/tts/run_all.py ~/tts_work/tr`(품질 기준 §5 반영됨), 끝나면 "GPU 끝" → `tools/review_html.py data/review/REVIEW_tr.html <편…>` → "REVIEW_tr 갱신".
4. **앱 연결** — 리뷰 통과 뒤 pubspec 에 R*/주제 폴더, DialogueService·seed 새 구조, 음성 매니페스트(`content_sync`)·`dialogue_audio.dart`(일본어앱 DIALOGUE_AUDIO.md §3). 레마는 `add_lemmas.py` 를 새 구조로 고쳐 missing_lemmas → uk.
5. 조음 그림(`assets/images/ipa/places_of_articulation.png`)은 임시 — 출시 전 Grok 그림으로 교체.

- 회화 작성이 풀리면: `docs/DIALOGUE_tr.md`(독음 표기표·턴 길이) + 공통 원칙 → 새 구조(R1~R4·주제별 JSON) · 턴에 `align`·`morph` 채우기 · 장면 컷 요청(편당 4장, 한자 세션 경유).
- 접사 자동 분석 개선: 알려진 어긋남 — `ısmarlıyorum` → ısmarl+ıyor(원래 ısmarla+yor), `gezdireyim` → gezdire+yim(원래 gezdir+eyim), 한 글자 접사(-e/-a, -i/-ı …)는 일부러 빼 둠.
- 장면 컷이 생기기 전엔 리더 그림이 단어 그림으로 대신 나온다(예: 「Ben」 → 공유 그림 「나」가 여성) — 컷이 오면 자연히 바뀐다.

## 회화·Grok 규칙(사용자 지시 2026-11-03, talkverse.uk 세션 전달 — 회화 작업이 풀리면 적용)

- 반전 비율(공통 원칙 §9): 카오스 30% 이상 · 연애·플러팅 편마다 심쿵 한 줄(여성 주도 편 더 많이) · 편마다 `twist_type`(chaos·slip·reveal·emotion·ignore) · 새 편은 왕초보·초급 위주.
- 장면 그림 = A·B 쌍 1컷, 말풍선·글자 없음, 인물 기준 그림(`CHARACTERS.md` + 시트) 첨부. 원칙 https://talkverse.uk/talkverse/dialogue-rules/
- Grok·Gemini: 그림은 한자 세션 경유. 직접 쓸 땐 M4 `~/chrome-grok` 쿠키를 **M4 안에서** 자기 폴더로 복사 → 자기 포트(배정표 `GROK_CHROME_PORTS.md`)로 띄우고 M6 에서 `ssh -fN -L` 터널.
  상세 `/Users/talkverse/talkverse/GROK_M4_LOGIN.md`, 예 `~/talkverse/ko/tools/grok_base.py`. 사용자 지시 있을 때만 켜고, 탭은 건마다 닫고, 끝나면 Chrome 끄기.
- 2026-11-03: **Grok 작업은 사용자가 따로 지시할 때까지 시작하지 않는다.** M4 Grok 이 새 계정으로 바뀜(원본 `~/chrome-grok`, 9222, 예전 계정은 11/9 까지 한도) — 새 계정엔 프로젝트·챗·GitHub 커넥터 없음.
  시작할 때 순서: ① 쿠키를 M4 안에서 `~/chrome-grok` 에서 다시 복사 ② 샘플 1~2개 먼저 시험 ③ 결과를 PushNotification 으로 보내 사용자 통과 요청 ④ 통과 뒤 본작업.
- Grok 회화 재작성·장면 컷 요청문 작성법(중국어앱 세션 정리, 실제로 통과한 방식): `/Users/talkverse/talkverse/GROK_PROMPT_GUIDE.md` — 틀은 `~/talkverse/zh/tools/`(prompts/rewrite_grok.md·rewrite_request.py·scene_prompts.py·grok_*.py)를 복사해 언어 코드만 바꾼다.

## 공통 절차

- 빌드 전 실제 빌드 수 `ps -axo args= | grep -c '^[^ ]*dartvm .*flutter_tools'` 3 이상이면 기다림(`pgrep -f flutter_tools.snapshot` 은 다른 세션의 대기 명령까지 세어 서로 멈춘다, 11-05). 시뮬레이터는 자기 것 1대(`ACEBB37E…` iPad Pro 11)만, 끝나면 shutdown.
- 로컬 Android: `flutter build apk --release --build-number=<같은 커밋의 CI 번호>` → 서명 SHA-1 `9cc4…476b`·versionCode 확인 → `bash tools/zealot_push.sh "<한 줄>"` → PC 백업. **빌드가 실패하면 업로드하지 말 것**(옛 APK 가 올라간다). `cannot find symbol …Plugin` 이면 `flutter clean && flutter pub get`.
- iOS: `bash tools/ios_release.sh`(백그라운드, 약 5분) — 빌드 번호 KST yymmddHHMM.
- 빌드 뒤 잡음 되돌리기: `analysis_options.yaml`·`android/gradle.properties`·`xcschemes`. 커밋은 경로 지정, CRLF 잡음 금지.
- ⚠ `ios/Flutter/Debug.xcconfig`·`Release.xcconfig` 의 `#include? "Pods/…"` 줄과 `ios/Runner.xcworkspace/contents.xcworkspacedata` 의 Pods 연결은 커밋하지 않되 **되돌리지 말 것** — 지우면 iOS 아카이브가 `Module 'flutter_tts' not found` 로 실패(2026-11-03). 지웠으면 `cd ios && pod install` 후 두 줄을 맨 위에 다시 넣는다.
- 서명 키는 새로 만들지 않는다(아래 「운영 규칙」). 아이콘은 talkverse.uk 세션 담당.

## 운영 규칙 — 저장소 CLAUDE.md 에서 옮김(2026-12-02, 사용자 tr 창 「지워」로 CLAUDE.md 삭제)

지금도 맞는 것만 옮겼다. 옛 화면 구성·콘텐츠 초안 설명·「앱 업데이트」 타일 설명은 낡아서 버림(필요하면 git 기록 `git show f2a6d91:CLAUDE.md`).

**서명 — 새 키를 만들지 않는다**
- 폰에 깔린 앱과 같은 키로만 덮어 설치된다. 키가 바뀌면 앱을 지우고 다시 깔아야 하고 **학습 기록이 사라진다.**
- SHA-1 `9C:C4:BC:93:26:38:BE:43:A3:98:2D:F2:0B:71:C4:75:02:88:47:6B`. 확인: `apksigner verify --print-certs <apk> | grep SHA-1`.
- 로컬: `android/key.properties` + `android/app/signing-key.jks` 가 이미 있다(둘 다 `.gitignore`, 커밋 금지). **M6·M4 의 `~/.android/debug.keystore` 는 다른 키** — 그것을 복사해 덮어쓰지 말 것. 잃어버리면 Doppler `keys/prd` `SIGNKEY_TALKVERSE_TR_ANDROID_APP_SIGNING_KEY_JKS`(base64)에서 되살린다.
- CI: 리포 시크릿 `ANDROID_DEBUG_KEYSTORE_BASE64` 를 `Restore signing key` 단계가 되살려 서명한다. 이 단계를 지우거나 release 서명을 `signingConfigs.getByName("debug")` 로 되돌리지 말 것(러너는 debug 키를 매번 새로 만든다 — 2026-09-10 사고).
- 설치가 `INSTALL_FAILED_UPDATE_INCOMPATIBLE` 로 실패하면 앱을 지우지 말고 서명부터 확인.

**폰 설치(케이블)**: 듀얼 메신저(user 95)·보안 폴더(user 150)가 있어 프로필을 안 주면 아이콘이 둘 생긴다 → `adb -s R3CY20HDN2K install --user 0 -r <apk>`.

**배포 흐름**
- `master` 푸시 → `.github/workflows/release.yml` 이 서명 APK 와 `latest.json` 을 `latest` 릴리스에 올린다. **빌드 번호 = 워크플로 실행 번호** — 로컬 빌드는 같은 커밋의 CI 번호를 `--build-number` 로 준다.
- `**.md`·`ios/**`·`docs/**`·`tools/**` 만 바뀐 푸시는 Android 빌드를 건너뛴다.
- Zealot 앱이름 **터키어유니버스**(바꾸면 다른 앱이 새로 생김). 올리기 `bash tools/zealot_push.sh ["한 줄"]`(빌드는 안 함, 서명이 다르면 올리지 않음). APK 백업 PC `D:\OneDrive\app project\talkverse-tr\talkverse-tr-latest.apk`.
- iOS: `ios-build.yml`(서명 없는 IPA, 확인용) · `ios-testflight.yml`(Variables `IOS_TESTFLIGHT_ENABLED=true` 일 때만). 절차 `docs/ios-build-and-testflight.md`. `Info.plist` 의 마이크·음성 인식 권한 문구를 지우면 크래시.

**공개 저장소**
- 이름 `talkverselab/talkverse-tr`, 공개(앱이 토큰 없이 APK 를 받으려면 공개여야 함).
- **출처를 드러내지 않는다**: 자막·말뭉치 제공처, 책 이름·쪽수, 드라마·영화 제목을 코드·에셋·문서·파일명·화면 문구 어디에도 남기지 않는다. 저작권 있는 원문도 넣지 않는다(단어·빈도 통계만, 문장은 자체 제작). 한 번 커밋되면 기록에 남는다.

**코드 규칙**
- 화면 문구는 `tr('한국어')` / `trf('{0}개', [n])` 로 감싸고 `lib/core/l10n_dict.dart` 의 `kDictEn`·`kDictJa`·`kDictZh` 에 한 줄씩 넣는다. `tr()` 은 const 가 아니다. 회화·단어·문법 내용은 번역 대상이 아니다.
- 플랫폼 판단은 `lib/core/platform.dart` 의 `isIOS`/`isAndroid` 만(`dart:io` Platform 직접 호출 금지). 화면 아래 고정 버튼·목록 바닥은 `bottomInset(context)` 를 더한다. 글자 확대 상한 1.2배. iOS 재생 카테고리(playback) 설정은 지우지 말 것.
- 대화 턴의 대상어 칸 이름은 `es`(옛 틀의 흔적), 한글 독음은 `rd`(`KoReadingText` 로 독음 토글 연동). 회화를 쓸 때 `docs/DIALOGUE_tr.md`.
