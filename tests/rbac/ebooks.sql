-- A known ebook's ISBN never gets onto a book, whoever or whatever writes it.
do $$
declare
  s uuid := gen_random_uuid();
  v uuid := gen_random_uuid();
begin
  insert into public.series (id, title_display) values (s, 'Ebook check');
  -- New books: the ebook's ISBN (No Longer Heroine-style, and Kodansha's ebook-only block) and its cover are left out.
  insert into public.ebook_isbns (isbn) values ('9781975346492') on conflict do nothing;
  insert into public.volumes (id, series_id, number, edition, isbn, cover_url, source)
  values (v, s, 1, 'standard', '9781975346485', 'https://example.com/print.jpg', 'imported');
  insert into public.volumes (series_id, number, edition, isbn, cover_url, source)
  values (s, 2, 'standard', '9781975346492', 'https://example.com/e.jpg', 'imported'),
         (s, 3, 'standard', '9781642125153', null, 'manual');
  if exists (select 1 from public.volumes where series_id = s and number in (2, 3) and (isbn is not null or cover_url is not null)) then
    raise exception 'an ebook''s ISBN or cover was saved on a new book';
  end if;
  -- A lookup that finds the ebook again doesn't replace the print book.
  update public.volumes set isbn = '9781975346492', cover_url = 'https://example.com/e.jpg' where id = v;
  if (select isbn || cover_url from public.volumes where id = v) <> '9781975346485https://example.com/print.jpg' then
    raise exception 'an ebook''s ISBN replaced a print one';
  end if;
  -- Another print ISBN still can.
  update public.volumes set isbn = '9781975346508' where id = v;
  if (select isbn from public.volumes where id = v) <> '9781975346508' then raise exception 'a print ISBN was refused'; end if;
  -- TOKYOPOP's second set of numbers (Faeries' Landing 3 and 9, Dark Metro), but not its paperbacks among and around them.
  if not (public.is_ebook_isbn('9781427821072') and public.is_ebook_isbn('9781427821195') and public.is_ebook_isbn('9781427828514'))
    or public.is_ebook_isbn('9781427820051') or public.is_ebook_isbn('9781427820112') or public.is_ebook_isbn('9781427825513')
    or public.is_ebook_isbn('9781427818904') or public.is_ebook_isbn('9781427830166') or public.is_ebook_isbn(null) then
    raise exception 'TOKYOPOP''s second numbers are told apart wrongly';
  end if;
  insert into public.volume_printings (volume_id, isbn) values (v, '9781975346492');
  if exists (select 1 from public.volume_printings where volume_id = v) then raise exception 'an ebook was saved as a printing'; end if;
  -- A volume that came out only as an ebook isn't added back empty, or with that ISBN; one entered
  -- by hand or with a print ISBN is.
  update public.series set digital_only_books = '{standard:7,standard:8,standard:9,omnibus:7}' where id = s;
  insert into public.volumes (series_id, number, edition, isbn, source)
  values (s, 7, 'standard', null, 'inferred'), (s, 8, 'standard', '9781975346492', 'imported'),
         (s, 7, 'omnibus', null, 'imported'), (s, 10, 'standard', null, 'inferred');
  if (select array_agg(number || edition) from public.volumes where series_id = s and number > 3) <> '{10standard}' then
    raise exception 'an ebook-only volume was added back empty, or another one was refused';
  end if;
  insert into public.volumes (series_id, number, edition, isbn, source)
  values (s, 8, 'standard', '9781975346515', 'imported'), (s, 9, 'standard', null, 'manual');
  if (select count(*) from public.volumes where series_id = s and number in (8, 9)) <> 2 then
    raise exception 'a printed or hand-entered volume was refused';
  end if;
  delete from public.series where id = s;
end;
$$;
