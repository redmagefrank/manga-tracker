# ISBNdb

A paid ISBN catalogue. The job (mode `isbndb`, every
10 minutes) asks it once about each series that has volumes without an ISBN, and notes the answer in
`isbndb_test`.

## What gets saved

A book is saved when all of these hold:

- its title, author, publisher and volume number fit the series;
- a cover site, or Open Library's record of the edition, shows it is a printed book;
- its ISBN fits those of the volumes around it;
- the check every source's books go through (`book-identity.ts`) has nothing against it, going by ISBNdb and by
  Open Library's record. That one tells a related series' books apart (Battle Angel Alita: Last Order).

A novel often carries the manga's title, writer and publisher. When a book may be one, or doesn't name the
manga's artist, Google Books is asked which it is. If that doesn't tell and the manga comes from a novel, it is held.

Yen Press gives its ebooks ISBNs like its paperbacks'. Its own pages settle those (`yen_titles`, read by the
`isbn-check` job); one they don't list as a paper book is held. Its light
novels are refused.

TOKYOPOP gave its older books a second set of numbers around 2010, for ebooks and reissues. Cover sites show the paperback's
cover for them too, so `is_ebook_isbn` keeps those numbers off volumes.

A book whose Open Library record says it's the ebook is refused, also when a cover site has a picture for it.

An ISBN refused in `isbn_checks` is never saved.

A novel publisher or label, or a publisher the series isn't known to have, is a warning. The book still
gets in if it names the manga's own artist. When a detail is missing or doesn't fit, Open Library's record of the
same ISBN is asked. What is still unclear goes in `isbndb_test.held` with the reason. Clear ebooks,
novels and other books are refused, and listed there too (`ebook`, `a novel`, `another book`,
`another series' book`).

```sql
select s.title_display, h.* from isbndb_test t join series s on s.id = t.series_id,
  jsonb_to_recordset(t.held) h(number int, edition text, isbn text, why text)
where h.why not in ('ebook', 'a novel', 'another book', 'another series'' book');
```

## Steps

`admin.settings` `isbndb` says how far it may go:

| Value | What it does |
| --- | --- |
| `test` | Asks again about the first test's 125 series, saves nothing |
| `batch` | Saves for 50 series, then waits so their covers can be checked |
| `on` | All the others |
| `off` | Nothing |

An ISBN from ISBNdb may only be saved with `isbndb_save`, which notes it in `admin.isbndb_isbns` with
what the volume had before. It saves only in the steps `batch` and `on`.

## Its dates, descriptions and covers

They are asked for by ISBN, 100 at a time, for every book in the catalogue, and kept in their own table
`isbndb_books` and their own bucket `isbndb-covers`. Nothing is copied into `volumes`. The app shows a
date or cover from there only for a book that has none from another source, and the description with the
large cover (press and hold). Alerts and the health check don't use them. A cover file is saved only for a
book without one, and deleted once another source has it. At most 100 MB of covers are kept.

ISBNdb counts each ISBN of a bulk request against the plan's daily limit (5,000). So while series wait for
the search, only books without a cover or a date are asked about.

Some ISBNs saved in the catalogue are wrong, so a book is used only when its title, volume number and
author (or publisher, when no author is given) fit the volume. For an ISBN another source has confirmed
(`isbn_checks`), only a novel or another author's book counts against it. Otherwise only the reason is kept, in
`doubt`. That makes a list of ISBNs to look at:

```sql
select s.title_display, v.number, v.edition, v.isbn, b.doubt from isbndb_books b
  join volumes v on v.isbn = b.isbn join series s on s.id = v.series_id where b.doubt is not null order by 1, 2;
```

ISBNdb's terms (its answers of December 29 and 31, 2026): while the subscription is active, its covers, dates and
descriptions may be stored and shown in the app, but not handed out in bulk. Covers are downloaded in the run that asks for
them, as the address of the original stops working after two hours; no address is saved. Within 30 days of the subscription ending,
all of it but the bare ISBNs must be deleted. Nothing here does that by itself: run `isbndb_remove_all` below.
The daily copy of readers' collections (backups.md) holds none of it.

## If ISBNdb asks us to remove one book

It passes on rights holders' requests, and the book's data must go within 14 days. In the Supabase SQL editor:

```sql
select admin.isbndb_remove_book('9781234567890');
```

This removes ISBNdb's cover, date and description of that book, and notes the ISBN in `admin.isbndb_removed_books` so
they are never asked for or saved again. The cover file goes within about ten minutes; a phone may show its own copy for up to
a day. The book stays in the catalogue, with what other sources gave, their cover included.

## Relying on it less

Every lookup of a series also looks for ISBNdb's ISBNs in the other sources, by title, as if they were
missing. The same ISBN found is noted as confirmed; another one replaces it. Each series with
unconfirmed ones gets such a lookup about once a week, without needing the key. A page found by
searching for ISBNdb's ISBN doesn't count: it can give a cover or a date, but the number is still theirs.

## If ISBNdb asks us to stop

Run this in the Supabase SQL editor:

```sql
select admin.isbndb_remove_all();
```

It can't be undone. It stops the lookups for good and removes:

- its dates, descriptions and covers (the cover files go within about ten minutes, with the covers job);
- the notes of what it found;
- every ISBN only ISBNdb gave that is still on its volume, and the cover found by it (saved copies are deleted by
  the cover jobs afterwards);
- volumes that were only added because of ISBNdb, unless someone marked them or was alerted to them:
  those stay, without the ISBN;
- those volumes' entries in the change log since then.

It leaves alone:

- everything from the other sources, including release dates they gave;
- a volume whose ISBN another source has confirmed or replaced since, or that a person entered by hand;
- readers' marks.

The series it touched are looked up again with the other sources, which may find some of the same
ISBNs themselves.

It can't reach Supabase's own backups, which expire by themselves, or lists people have already
exported. Afterwards, delete the secret `ISBNDB_API_KEY` and cancel the subscription.

`update admin.settings set value = 'off' where key = 'isbndb'` only pauses the lookups.
