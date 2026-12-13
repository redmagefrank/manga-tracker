// Title normalization for duplicate detection across English, Japanese and romaji names.
// Pure functions with no imports so they can be unit tested with plain Node.

const HIRAGANA_START = 0x3041;
const HIRAGANA_END = 0x3096;
const KATAKANA_OFFSET = 0x60;

/** Converts katakana to hiragana so both scripts romanize the same way. */
export function katakanaToHiragana(input: string): string {
  let out = '';
  for (const ch of input) {
    const code = ch.codePointAt(0)!;
    if (code >= HIRAGANA_START + KATAKANA_OFFSET && code <= HIRAGANA_END + KATAKANA_OFFSET) {
      out += String.fromCodePoint(code - KATAKANA_OFFSET);
    } else {
      out += ch;
    }
  }
  return out;
}

// Modified Hepburn, as used by AniList and MangaDex romaji titles.
const DIGRAPHS: Record<string, string> = {
  きゃ: 'kya',
  きゅ: 'kyu',
  きょ: 'kyo',
  しゃ: 'sha',
  しゅ: 'shu',
  しょ: 'sho',
  ちゃ: 'cha',
  ちゅ: 'chu',
  ちょ: 'cho',
  にゃ: 'nya',
  にゅ: 'nyu',
  にょ: 'nyo',
  ひゃ: 'hya',
  ひゅ: 'hyu',
  ひょ: 'hyo',
  みゃ: 'mya',
  みゅ: 'myu',
  みょ: 'myo',
  りゃ: 'rya',
  りゅ: 'ryu',
  りょ: 'ryo',
  ぎゃ: 'gya',
  ぎゅ: 'gyu',
  ぎょ: 'gyo',
  じゃ: 'ja',
  じゅ: 'ju',
  じょ: 'jo',
  びゃ: 'bya',
  びゅ: 'byu',
  びょ: 'byo',
  ぴゃ: 'pya',
  ぴゅ: 'pyu',
  ぴょ: 'pyo',
  ぢゃ: 'ja',
  ぢゅ: 'ju',
  ぢょ: 'jo',
  てぃ: 'ti',
  でぃ: 'di',
  ふぁ: 'fa',
  ふぃ: 'fi',
  ふぇ: 'fe',
  ふぉ: 'fo',
  しぇ: 'she',
  ちぇ: 'che',
  じぇ: 'je',
  うぃ: 'wi',
  うぇ: 'we',
  うぉ: 'wo',
  ゔぁ: 'va',
  ゔぃ: 'vi',
  ゔぇ: 've',
  ゔぉ: 'vo',
};

const MONOGRAPHS: Record<string, string> = {
  あ: 'a',
  い: 'i',
  う: 'u',
  え: 'e',
  お: 'o',
  か: 'ka',
  き: 'ki',
  く: 'ku',
  け: 'ke',
  こ: 'ko',
  さ: 'sa',
  し: 'shi',
  す: 'su',
  せ: 'se',
  そ: 'so',
  た: 'ta',
  ち: 'chi',
  つ: 'tsu',
  て: 'te',
  と: 'to',
  な: 'na',
  に: 'ni',
  ぬ: 'nu',
  ね: 'ne',
  の: 'no',
  は: 'ha',
  ひ: 'hi',
  ふ: 'fu',
  へ: 'he',
  ほ: 'ho',
  ま: 'ma',
  み: 'mi',
  む: 'mu',
  め: 'me',
  も: 'mo',
  や: 'ya',
  ゆ: 'yu',
  よ: 'yo',
  ら: 'ra',
  り: 'ri',
  る: 'ru',
  れ: 're',
  ろ: 'ro',
  わ: 'wa',
  ゐ: 'i',
  ゑ: 'e',
  を: 'o',
  ん: 'n',
  が: 'ga',
  ぎ: 'gi',
  ぐ: 'gu',
  げ: 'ge',
  ご: 'go',
  ざ: 'za',
  じ: 'ji',
  ず: 'zu',
  ぜ: 'ze',
  ぞ: 'zo',
  だ: 'da',
  ぢ: 'ji',
  づ: 'zu',
  で: 'de',
  ど: 'do',
  ば: 'ba',
  び: 'bi',
  ぶ: 'bu',
  べ: 'be',
  ぼ: 'bo',
  ぱ: 'pa',
  ぴ: 'pi',
  ぷ: 'pu',
  ぺ: 'pe',
  ぽ: 'po',
  ぁ: 'a',
  ぃ: 'i',
  ぅ: 'u',
  ぇ: 'e',
  ぉ: 'o',
  ゃ: 'ya',
  ゅ: 'yu',
  ょ: 'yo',
  ゎ: 'wa',
  ゔ: 'vu',
};

/**
 * Romanizes hiragana and katakana (modified Hepburn, long vowels unmarked).
 * Kanji pass through unchanged: reading kanji needs a dictionary, so titles in kanji
 * are matched through the romaji title AniList already provides.
 */
export function kanaToRomaji(input: string): string {
  const s = katakanaToHiragana(input);
  const chars = [...s];
  let out = '';
  for (let i = 0; i < chars.length; i++) {
    const ch = chars[i];
    const pair = ch + (chars[i + 1] ?? '');
    if (ch === 'っ') {
      // Sokuon doubles the next consonant (ch -> tch).
      const next = DIGRAPHS[(chars[i + 1] ?? '') + (chars[i + 2] ?? '')] ?? MONOGRAPHS[chars[i + 1] ?? ''];
      if (next) out += next.startsWith('ch') ? 't' : next[0];
      continue;
    }
    if (ch === 'ー') {
      // Long vowel mark: repeat the previous vowel.
      const prev = out.at(-1);
      if (prev && 'aeiou'.includes(prev)) out += prev;
      continue;
    }
    if (DIGRAPHS[pair]) {
      out += DIGRAPHS[pair];
      i++;
      continue;
    }
    if (MONOGRAPHS[ch] !== undefined) {
      // ん before a vowel or y is written n' in Hepburn; for matching we keep plain n.
      out += MONOGRAPHS[ch];
      continue;
    }
    out += ch;
  }
  return out;
}

/**
 * Normalizes a title for comparison:
 * NFKC folds full-width letters and digits, accents are stripped, case is lowered,
 * kana is romanized, punctuation becomes spaces and spaces are collapsed.
 * Macrons are stripped, so "Shōnen" becomes "shonen". Use titleKeys for matching,
 * which also adds a long-vowel-collapsed form so "Shounen" meets "Shōnen".
 */
export function normalizeTitle(input: string): string {
  let s = input.normalize('NFKC');
  s = kanaToRomaji(s);
  s = s.normalize('NFD').replace(/[̀-ͯ]/g, ''); // strip accents and macrons
  s = s.toLowerCase();
  s = s.replace(/&/g, ' and ');
  s = s.replace(/['’‘`]/g, ''); // apostrophes join words: "Frieren's" -> "frierens"
  s = s.replace(/[^\p{L}\p{N}]+/gu, ' ');
  s = s.replace(/\s+/g, ' ').trim();
  return s;
}

/** Collapses romaji long vowels (ou, oo, uu, ei is kept) to a single vowel. */
export function collapseLongVowels(normalized: string): string {
  return normalized.replace(/ou/g, 'o').replace(/oo/g, 'o').replace(/uu/g, 'u');
}

/**
 * Every comparison key for one title: the normalized form, plus the long-vowel-collapsed
 * form when it differs. Two titles refer to the same series when any keys overlap.
 */
export function titleKeys(input: string): string[] {
  const base = normalizeTitle(input);
  if (!base) return [];
  const collapsed = collapseLongVowels(base);
  return collapsed === base ? [base] : [base, collapsed];
}

export type TitleEntry = { title: string; normalized: string; lang: string };

/** Builds the set of names stored for a series, one entry per distinct normalized form. */
export function buildTitleEntries(names: {
  romaji?: string | null;
  english?: string | null;
  native?: string | null;
  synonyms?: (string | null | undefined)[] | null;
}): TitleEntry[] {
  const raw: { title: string; lang: string }[] = [];
  if (names.romaji) raw.push({ title: names.romaji, lang: 'romaji' });
  if (names.english) raw.push({ title: names.english, lang: 'en' });
  if (names.native) raw.push({ title: names.native, lang: 'ja' });
  for (const syn of names.synonyms ?? []) if (syn) raw.push({ title: syn, lang: 'synonym' });

  const seen = new Set<string>();
  const out: TitleEntry[] = [];
  for (const r of raw) {
    for (const normalized of titleKeys(r.title)) {
      if (seen.has(normalized)) continue;
      seen.add(normalized);
      out.push({ title: r.title, normalized, lang: r.lang });
    }
  }
  return out;
}

/** How closely one name matches a typed query. 0 means no direct text match. */
export function matchScore(name: string, query: string): number {
  const nameKeys = titleKeys(name);
  const queryKeys = titleKeys(query);
  let best = 0;
  for (const k of nameKeys) {
    for (const q of queryKeys) {
      if (!q) continue;
      let s = 0;
      if (k === q) s = 100;
      else if (k.startsWith(q)) s = 80;
      else if ((' ' + k).includes(' ' + q))
        s = 60; // a later word starts with the query
      else if (k.includes(q)) s = 40;
      else if (k.replace(/ /g, '').includes(q.replace(/ /g, ''))) s = 30; // spacing differs: "onepiece"
      if (s > best) best = s;
    }
  }
  return best;
}

export type Ranked<T> = { item: T; score: number; matchedName: string | null };

/**
 * Orders items by their best-matching name. Items with equal scores keep their
 * incoming order (the search service's own relevance), and items with no direct
 * text match (found through an alias the service knows) come last. Names from
 * `secondary` (such as alternative titles) count for less than the main titles, so a
 * series whose title starts with the query stays ahead of one whose alias does.
 */
export function rankByQuery<T>(
  items: T[],
  names: (item: T) => (string | null | undefined)[],
  query: string,
  secondary?: (item: T) => (string | null | undefined)[],
): Ranked<T>[] {
  return items
    .map((item, index) => {
      let score = 0;
      let matchedName: string | null = null;
      const consider = (n: string | null | undefined, penalty: number) => {
        if (!n) return;
        const raw = matchScore(n, query);
        const s = raw ? Math.max(1, raw - penalty) : 0;
        if (s > score) {
          score = s;
          matchedName = n;
        }
      };
      for (const n of names(item)) consider(n, 0);
      for (const n of secondary?.(item) ?? []) consider(n, SECONDARY_PENALTY);
      return { item, score, matchedName, index };
    })
    .sort((a, b) => b.score - a.score || a.index - b.index)
    .map(({ item, score, matchedName }) => ({ item, score, matchedName }));
}

/** How much less an alternative title's match counts: "starts with" drops below "a later word starts with". */
const SECONDARY_PENALTY = 25;

/**
 * Turns typed text into a SQL "ilike" pattern piece: letters, digits and spaces stay, and
 * anything else (apostrophes, punctuation) becomes "_", which matches any one character.
 */
export function likeFragment(query: string): string {
  return query
    .trim()
    .toLowerCase()
    .replace(/[^\p{L}\p{N} ]/gu, '_');
}
