# 화면 문구 다시 옮기기(Fable) — 담당에게 주는 글

You are re-translating the Korean UI strings of a Turkish-learning app into the target language, improving an earlier draft made by a weaker model. Work in /Users/talkverse/talkverse/tr. First read data/i18n/TRANSLATE_BRIEF.md (Korean) and follow its rules exactly (placeholders, what stays untranslated/blank, terms, no Hangul in values).

Input: data/i18n/parts_redo/<code>/p1.json … p6.json — each {"s0001": {"ko": Korean source, "old": earlier translation (may be "" when intentionally left blank per rule 7 or simply missing)}}. Translate ALL parts including the last small one.

For every id write the best translation: natural, concise app-UI wording as a native product writer would put it; keep "old" when it is already right, fix it when it is literal, awkward, inconsistent in terminology, or wrong. Decide blanks yourself by rule 7 — do not copy a wrong blank: language names, weekday letters and short labels must be translated. Only these stay blank: Korean particle/ending fragments (koMarkers in lib/services/tr_affixes.dart and josa tables), bare Hangul letter readings in lib/services/tr_phonetics.dart (외, 위, 오, 으, 시, 가 …), regex pieces and developer log lines.

- Where a Korean sound is used to explain a Turkish sound (rule 5, including the "similar Korean sound" values), re-anchor it to sounds a speaker of the target language knows (or a widely known foreign sound); drop notes that only make sense for Koreans.
- Check ambiguous short labels against how the app uses them (grep the Korean string under lib/).
- Known double-use keys: 「일」「수」「목」 etc. are weekday letters (월화수목금토일) — translate as weekday abbreviations. 「한국어」 as a flashcard side label means the learner's own language (the target language), 「한→외」/「외→한」 = own language ↔ Turkish. 「인길리제」「카나다」 are Hangul readings of Turkish İngilizce / Kanada → write the Turkish spellings. 「단, 디저트」 is a gloss of tatlı = sweet, dessert. 「{0}회」 in the sense course is a lesson number. 「최상급」 is a level name (top level), not the grammar term.
- Keep terminology consistent across all parts.

Output: data/i18n/work/<code>/p1.json … as {"s0001": "translation", …} containing every id of the matching input part (same ids, none missing); save each part as you finish it. Do not edit any other file in the repo (scratch scripts go in the system temp dir), do not run git. When done run `python3 tools/i18n/assemble_ui.py <code>` and fix reported problems until it prints 「통과」; also verify yourself that each output part has exactly the ids of its input part.

Final reply: the one-line result, how many values you changed from "old", and two or three judgment calls (short).
