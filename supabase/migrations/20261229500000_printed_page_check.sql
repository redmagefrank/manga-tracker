-- Google Books sometimes sends a title page, back cover or contents page as a book's cover
-- (+Anima 2, Othello 4, Tokyo Mew Mew 4). The server now checks Google's pictures for that, and
-- saves under a new mark (c4), so covers saved since this morning's update are checked again.
-- Safe to run again.
update public.volumes set cover_checked_at = null where cover_path like '%-c3-%';
