// Lookup settings for a series added by its name: the title printed on the books and the
// English publisher. Setting a publisher makes the series one edition of a work printed more
// than once (for example Kodansha's 12-volume Pretty Guardian Sailor Moon).

import { useState } from 'react';
import { View } from 'react-native';

import { Button, ErrorText, Field, T } from '@/components/ui';
import { Spacing } from '@/constants/theme';
import { saveLookupSettings } from '@/lib/data';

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
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  if (!open) return <Button small kind="secondary" label="Lookup settings" onPress={() => setOpen(true)} />;

  async function save() {
    setBusy(true);
    setError(null);
    try {
      await saveLookupSettings(seriesId, booksTitle, pub);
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
      <ErrorText error={error} />
      <View style={{ flexDirection: 'row', gap: Spacing.two }}>
        <Button small label="Save and look up" onPress={save} busy={busy} />
        <Button small kind="secondary" label="Cancel" onPress={() => setOpen(false)} />
      </View>
    </View>
  );
}
