# Manga Tracker

Track the manga you read and the volumes on your shelf, on iPhone, Android and the web.

**Phase 1 (this version)** covers the tracker core:

- Type-ahead search: suggestions appear as you type in English, romaji or Japanese, closest match first, with series already in your library at the top. Every known name is stored and normalized, so the same series is never added twice.
- English volumes released to date are filled in automatically from Google Books, with release dates, ISBNs and the next upcoming volume. The list refreshes weekly or on demand; volumes entered by hand are never overwritten.
- Cover thumbnails for every series.
- A reading counter per series, with reading status and a "where I read it" source and link (MANGA Plus, VIZ, K Manga, physical, or any URL).
- A volume grid per series with separate **Owned** and **Read** marks, plus Wishlist and Preordered. Volumes can be owned in any order.
- Missing volumes are highlighted. A gap below your highest owned volume is shown in red, and newer unowned volumes in amber.
- Series totals, for example `Owned 12 of 15 · 3 missing · latest vol. 15 (next: vol. 16, Mar 3, 2027)`.
- A Missing volumes view across the whole collection, to use as a shopping list.
- Chapters are tracked separately from volumes. Give a volume its chapter range and the app shows when its chapters were already read online, or which chapters are read but not in a volume yet.

Chapter and volume release alerts by push and email come in Phase 2 and 3. See the [plan](https://claude.ai/artifact/ERENgb51pib7CoEVLDFf86).

## Stack

- [Expo](https://expo.dev) (React Native, Expo Router, TypeScript) for iOS, Android and web from one codebase.
- [Supabase](https://supabase.com) for Postgres, sign-in and row-level security.
- [AniList GraphQL API](https://anilist.gitbook.io/anilist-apiv2-docs) for series metadata and covers.

## Setup

1. Create a free project at [supabase.com](https://supabase.com).
2. Apply the schema. Either paste each file in `supabase/migrations/` into the Supabase SQL editor and run them in order (oldest first), or use the CLI:
   ```bash
   npx supabase link --project-ref YOUR-PROJECT-REF
   npx supabase db push
   ```
3. Copy the environment file and fill in **Project Settings > API** values:
   ```bash
   cp .env.example .env.local
   ```
   For automatic volume lists, also add a free Google Books API key: in the [Google Cloud console](https://console.cloud.google.com/apis/credentials) enable the **Books API**, create an API key, and set `EXPO_PUBLIC_GOOGLE_BOOKS_API_KEY`. The key ships inside the app, so restrict it to the Books API (and to your site's address once it is hosted).
4. Install and run:
   ```bash
   npm install
   npx expo start          # press w for web, or scan the QR code with Expo Go
   ```
5. Create an account on the sign-in screen. If email confirmation is on in Supabase (Authentication > Providers > Email), confirm it from your inbox first.

## Checks

```bash
npm test            # title matching and collection logic
npm run typecheck
npx expo lint
```

## Layout

| Path | What it is |
| --- | --- |
| `src/app/` | Screens (Expo Router): library, search, series detail, missing volumes, sign-in |
| `src/lib/titles.ts` | Title normalization and kana romanization for duplicate detection |
| `src/lib/collection.ts` | Owned, Read, Missing and gap logic and the series totals line |
| `src/lib/data.ts` | Supabase reads and writes |
| `src/lib/anilist.ts` | AniList search |
| `src/lib/volumes.ts`, `src/lib/volume-parse.ts` | English volume import from Google Books |
| `src/components/typeahead.tsx` | Search box with suggestions dropdown |
| `supabase/migrations/` | Database schema, row-level security and the totals view |
| `tests/` | Unit tests (Node test runner) |
