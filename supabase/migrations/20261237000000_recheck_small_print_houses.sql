-- Small print publishers the print check didn't know (Crossed Hearts, Ink Pop, Alien Books, Omoi,
-- formerly Azuki, and others) had their series marked as not printed. Those titles are checked
-- again on the catalogue's next runs. Safe to run more than once.
update public.english_index e set print = null
where e.print is false
  and jsonb_typeof(to_jsonb(e.publishers)) = 'array'
  and exists (
    select 1 from jsonb_array_elements(to_jsonb(e.publishers)) p
    where p->>'type' ilike '%english%'
      and p->>'publisher_name' ~* '\y(crossed hearts|ink pop|manga mavericks|azuki|omoi|alien books|nakama press|antarctic press|marvel|dc comics|retrofit|blast books|blaft|devil''?s due|first comics|gen manga|no starch|nis america|peow2?|comix india|british museum press|asiapac|jademan|jr comics|mahjong pros|bubbles zine|bamboo press|creek (and|&) river)\y'
  );
