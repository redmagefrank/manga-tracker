-- Flat covers first: the server now prefers Penguin Random House's flat publisher cover when
-- Amazon's picture of the same book is shaped differently (an angled photo with the spine
-- showing). Every saved cover is checked again under this rule, a batch an hour; the saved
-- copy keeps showing until then. Safe to run again.
update public.volumes set cover_checked_at = null where cover_path is not null;
