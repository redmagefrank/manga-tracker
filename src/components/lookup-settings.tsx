// Lookup settings for a series added by its name: the title printed on the books and the
// English publisher. Setting a publisher makes the series one edition of a work printed more
// than once (for example Kodansha's 12-volume Pretty Guardian Sailor Moon). Shown to admins only:
// it changes the series for everyone who follows it.

import { useState } from 'react';
import { View } from 'react-native';

import { Button, ErrorText, Field, T } from '@/components/ui';
import { Spacing } from '@/constants/theme';
import { isbn13 } from '@shared/volume-parse.ts';

import { saveLookupSettings, setVolumeIsbns } from '@/lib/data';

export function LookupSettings({
  seriesId,
  publisher,
  onSaved,
}: {
  seriesId: string;
  publisher: string | null | undefined;
  onSaved: () => void;
}) {
  const [open, setOpen] = useState(false);
  const [booksTitle, setBooksTitle] = useState('');
  const [pub, setPub] = useState(publisher ?? '');
  const [isbnText, setIsbnText] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  if (!open) return <Button small kind="secondary" label="Lookup settings" onPress={() => setOpen(true)} />;

  async function save() {
    // A list of ISBNs, in volume order, replaces looking volumes up.
    const lines = isbnText
      .split(/[\n,;]+/)
      .map((l) => l.trim())
      .filter(Boolean);
    const isbns = lines.map((l) => isbn13(l));
    const bad = lines.filter((_, i) => !isbns[i]);
    if (bad.length) return setError(`These don't look like ISBNs: ${bad.join(', ')}`);
    setBusy(true);
    setError(null);
    try {
      if (isbns.length) await setVolumeIsbns(seriesId, isbns as string[]);
      else await saveLookupSettings(seriesId, booksTitle, pub);
      setOpen(false);
      onSaved();
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    }
    setBusy(false);
  }

  return (
    <View style={{ gap: Spacing.two }}>
      <T size={13} secondary>
        This series was added by its name. If its volumes aren&apos;t found, give the title as printed on the books. For
        one edition of a series printed more than once, give its English publisher too: only that publisher&apos;s books
        are looked up.
      </T>
      <Field
        label="Title on the books (optional)"
        value={booksTitle}
        onChangeText={setBooksTitle}
        placeholder="Sailor Moon"
      />
      <Field label="English publisher (optional)" value={pub} onChangeText={setPub} placeholder="Kodansha" />
      <T size={13} secondary>
        Or list the volumes&apos; ISBNs instead, one per line in volume order (volume 1 first). The app then uses
        exactly those books and stops looking them up.
      </T>
      <Field
        label="Volume ISBNs (optional)"
        value={isbnText}
        onChangeText={setIsbnText}
        multiline
        numberOfLines={6}
        placeholder={'9781935429746\n9781935429753\n…'}
        style={{ minHeight: 120, textAlignVertical: 'top' }}
      />
      <ErrorText error={error} />
      <View style={{ flexDirection: 'row', gap: Spacing.two }}>
        <Button small label="Save and look up" onPress={save} busy={busy} />
        <Button small kind="secondary" label="Cancel" onPress={() => setOpen(false)} />
      </View>
    </View>
  );
}
