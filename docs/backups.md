# Backups

Supabase's free plan makes no backups, so the app makes its own copy of what can't be looked up
again. Once a day the server saves one file, `readers-YYYY-MM-DD.json.gz`, in the private Storage
bucket `reader-backups`, reads it back to check it, and deletes files older than 30 days.

**In the copy:** each person's email, followed series, wishlist, owned and read marks, notes,
settings, alert history, bug reports and admin roles, plus the full details of every series and book
those point at.

**Not in it:** passwords, phone notification registrations, bug screenshots, covers, and the rest of
the catalog. A person who deletes their account is out of every copy 30 days later.

The job runs hourly at :24 (UTC) and stops at once when the day's copy exists, so a failed one is tried again
within the hour. The owner is emailed, at most once a day, when no copy was saved for a day and a
half, when owned and read marks halve from one day to the next, or when the second copy fails.
`select * from backup_log order by day desc;` in the SQL editor shows each day's result.

## A second copy, outside Supabase

The files above are lost with the Supabase project. To keep a second copy in Cloudflare R2:

1. In Cloudflare, under R2, create a bucket named `manga-tracker-backups`. Leave public access off.
2. Under R2's API tokens, let a token with Object Read & Write reach that bucket. It can be the covers
   token with this bucket added, or a new one.
3. In Supabase, under Edge Functions > Secrets, add `BACKUP_R2_BUCKET` = `manga-tracker-backups`. For a new
   token also add `BACKUP_R2_ACCESS_KEY_ID` and `BACKUP_R2_SECRET_ACCESS_KEY`.

The day's copy is there after the next run at :24, and one that fails is tried again every hour.

Never use the covers bucket: it is open to the web, and the job refuses it.

## Restoring

Call the `volume-alerts` function with its `x-alerts-secret` header and this body:

```json
{ "mode": "restore", "day": "2027-01-15", "email": "one@person.com", "apply": false }
```

- `apply`: false (the default) only counts what would come back. Look at that first, then send true.
- `email`: one person. Leave it out for everyone.
- `add_books`: true also puts back series and books that are gone from the catalog. Otherwise marks on them are
  left out and counted, since the book may have been removed for being wrong.
- `from`: `"r2"` reads the Cloudflare copy.

It only adds what is missing. It never changes or removes a mark that is there, so something a person has
since taken off their shelf comes back too: limit it with `email` where you can.

**In a new Supabase project:** run the migrations, deploy the functions and set the secrets, then invite people
again with the same email addresses. Restore with `"from": "r2"` and `"add_books": true`; people are matched by
email. Admin roles are not restored; set them by hand.
