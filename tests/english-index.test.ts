import assert from 'node:assert/strict';
import test from 'node:test';

import { muSeries, muYear, pickAniListMatch, printedInEnglish } from '../supabase/functions/_shared/english-index.ts';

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
