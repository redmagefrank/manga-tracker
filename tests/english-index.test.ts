import assert from 'node:assert/strict';
import test from 'node:test';

import {
  aniListFits,
  heldBack,
  muAdult,
  muSeries,
  muYear,
  pickAniListMatch,
  printedInEnglish,
} from '../supabase/functions/_shared/english-index.ts';

test('english list: printed or digital only, from the English publishers', () => {
  // Fullmetal Alchemist, as MangaUpdates lists it.
  assert.equal(
    printedInEnglish([
      { publisher_name: 'LINE Webtoon', type: 'English', notes: 'Webtoon Version; Digital' },
      { publisher_name: 'Square Enix', type: 'Original', notes: '2001' },
      { publisher_name: 'Viz', type: 'English', notes: '27 Vols - Complete | 18 Fullmetal Edition - Complete' },
    ]),
    true,
  );
  assert.equal(printedInEnglish([{ publisher_name: 'Coolmic', type: 'English', notes: 'Digital' }]), false);
  assert.equal(printedInEnglish([{ publisher_name: 'Yen Press', type: 'English', notes: 'Print & Digital' }]), true);
  assert.equal(printedInEnglish([{ publisher_name: 'Kodansha', type: 'Original' }]), false);
  assert.equal(printedInEnglish(undefined), false);
});

test('english list: matched to AniList only when one entry fits for sure', () => {
  const fma = {
    id: 30025,
    format: 'MANGA',
    countryOfOrigin: 'JP',
    startDate: { year: 2001 },
    title: { english: 'Fullmetal Alchemist', romaji: 'Hagane no Renkinjutsushi' },
  };
  const novel = { ...fma, id: 1, format: 'NOVEL' };
  const series = { names: ['Hagane no Renkinjutsushi', 'Full Metal Alchemist'], year: 2001, countries: ['JP'] };
  assert.equal(pickAniListMatch(series, [novel, fma])?.id, 30025);
  // A Korean entry with the same name isn't a Japanese manga's.
  assert.equal(pickAniListMatch(series, [{ ...fma, countryOfOrigin: 'KR' }]), null);
  // Too many years apart: a different series.
  assert.equal(pickAniListMatch(series, [{ ...fma, startDate: { year: 2015 } }]), null);
  // Two that fit: the one from the same year, or none.
  assert.equal(pickAniListMatch(series, [fma, { ...fma, id: 2, startDate: { year: 2002 } }])?.id, 30025);
  assert.equal(pickAniListMatch({ ...series, year: null }, [fma, { ...fma, id: 2 }]), null);
  assert.equal(pickAniListMatch(series, [{ ...fma, title: { english: 'Something else' } }]), null);
});

test('english list: a series of several volumes is never its one-shot original', () => {
  // As AniList and MangaUpdates list them: the one-shots share the romaji name, and in the
  // second case the year too.
  const oneShot = (id: number, year: number, romaji: string) => ({
    id,
    format: 'ONE_SHOT',
    countryOfOrigin: 'JP',
    startDate: { year },
    title: { english: null, romaji },
  });
  const manga = (id: number, year: number, romaji: string, english: string) => ({
    ...oneShot(id, year, romaji),
    format: 'MANGA',
    title: { english, romaji },
  });
  const komi = { names: ['Komi-san wa Komyushou desu.', "Komi Can't Communicate"], year: 2016, countries: ['JP'] };
  const komiShort = oneShot(86813, 2015, 'Komi-san wa Komyushou desu.');
  const komiFull = manga(97852, 2016, 'Komi-san wa, Komyushou desu.', "Komi Can't Communicate");
  assert.equal(pickAniListMatch({ ...komi, englishVolumes: 37 }, [komiShort, komiFull])?.id, 97852);
  assert.equal(pickAniListMatch({ ...komi, englishVolumes: 37 }, [komiShort]), null);
  const polar = { names: ['Seihantai na Kimi to Boku'], year: 2021, countries: ['JP'], englishVolumes: 8 };
  const both = [
    oneShot(128194, 2021, 'Seihantai na Kimi to Boku'),
    manga(147997, 2022, 'Seihantai na Kimi to Boku', 'You and I Are Polar Opposites'),
  ];
  assert.equal(pickAniListMatch(polar, both)?.id, 147997);
  // A one-shot printed as one book (Goodbye, Eri) still matches, with or without a count.
  const eri = { names: ['Sayonara Eri'], year: 2022, countries: ['JP'] };
  const eriShort = oneShot(146983, 2022, 'Sayonara Eri');
  assert.equal(pickAniListMatch({ ...eri, englishVolumes: 1 }, [eriShort])?.id, 146983);
  assert.equal(pickAniListMatch(eri, [eriShort])?.id, 146983);
});

test('english list: MangaUpdates years', () => {
  assert.equal(muYear('2001'), 2001);
  assert.equal(muYear('2001-2005'), 2001);
  assert.equal(muYear(''), null);
});

test('english list: a series no AniList entry fits is added from MangaUpdates', () => {
  const e = muSeries({ mu_id: 7, title: 'Acid Town', type: 'Manga', names: ['ACID TOWN', 'アシッド タウン'], genres: ['Drama'] });
  assert.equal(e?.row.mangaupdates_id, 7);
  assert.equal(e?.row.anilist_id, null);
  assert.equal(e?.row.country, 'JP');
  assert.ok(e!.titles.length >= 2);
  assert.equal(muSeries({ mu_id: 8, title: ' ', type: 'Manhwa' }), null);
});

test('english list: AniList decides what counts as adult', () => {
  const entry = (id: number, isAdult: boolean, year = 2012) => ({
    id,
    isAdult,
    format: 'MANGA',
    countryOfOrigin: 'JP',
    startDate: { year },
    title: { english: 'Made in Abyss', romaji: 'Made in Abyss' },
  });
  const series = { names: ['Made in Abyss'], year: 2012, countries: ['JP'] };
  assert.equal(muAdult([{ genre: 'Drama' }, { genre: 'Adult' }]), true);
  assert.equal(muAdult([{ genre: 'Mature' }]), false);
  assert.equal(muAdult(undefined), false);
  // Marked adult by MangaUpdates only: added.
  const ok = pickAniListMatch(series, [entry(1, false)]);
  assert.equal(ok?.id, 1);
  assert.equal(heldBack(ok, false, true), null);
  // Adult on AniList: matched and held, whatever MangaUpdates says.
  const adult = pickAniListMatch(series, [entry(2, true)]);
  assert.equal(adult?.id, 2);
  assert.equal(heldBack(adult, true, false), 'adult on AniList');
  // No sure entry: held if either site suggests it is adult, otherwise added from MangaUpdates.
  const two = [entry(3, true, 2011), entry(4, false, 2013)];
  assert.equal(pickAniListMatch(series, two), null);
  assert.ok(heldBack(null, aniListFits(series, two).some((c) => c.isAdult), false));
  assert.ok(heldBack(null, false, true));
  assert.equal(heldBack(null, false, false), null);
});
