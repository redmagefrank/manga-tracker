-- Found why some hand-entered volumes (the Zelda books, among others) went back to a guide book
-- or a reader's photo: a refresh filled their empty cover link with a listing's thumbnail (often
-- an Open Library upload), and the app treats a hand-entered volume's link as one a person chose,
-- so it came first. Refreshes no longer do that, and those thumbnails are cleared here: Open
-- Library links, and Google Books listing thumbnails (id=…), which a person picking a picture
-- in Fix this cover never sets. Open Library is also no longer picked automatically, so every
-- volume is checked again.
update public.volumes
set cover_url = null, cover_path = null, cover_checked_at = null
where source = 'manual'
  and cover_url is not null
  and (cover_url like '%openlibrary.org%' or (cover_url like '%books.google%' and cover_url not like '%vid=ISBN%'));

update public.volumes set cover_checked_at = null;
