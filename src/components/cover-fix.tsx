// "Why no cover?" sheet: says why no cover was found for a volume and lets you add the
// ISBN from the back of the book, or a link to a cover image, to fix it yourself.

import { isbn13 } from '@shared/volume-parse.ts';
import { useState } from 'react';
import { Modal, Pressable, StyleSheet, View } from 'react-native';

import { Button, ErrorText, Field, T } from '@/components/ui';
import { Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { fixVolumeCover } from '@/lib/data';

export type CoverFixTarget = { volumeId: string; title: string; reasons: string[] };

export function CoverFix({
  target,
  onClose,
  onSaved,
}: {
  target: CoverFixTarget | null;
  onClose: () => void;
  onSaved: () => void;
}) {
  const theme = useTheme();
  const [isbn, setIsbn] = useState('');
  const [link, setLink] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function save() {
    const cleanIsbn = isbn.trim() ? isbn13(isbn) : null;
    if (isbn.trim() && !cleanIsbn)
      return setError("That doesn't look like an ISBN. It's the 10 or 13 digits by the barcode.");
    const cleanLink = link.trim();
    if (cleanLink && !/^https:\/\/\S+$/i.test(cleanLink)) return setError('The image link should start with https://');
    if (!cleanIsbn && !cleanLink) return setError('Add an ISBN or an image link.');
    setBusy(true);
    setError(null);
    try {
      await fixVolumeCover(target!.volumeId, cleanIsbn, cleanLink || null);
      onSaved();
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    }
    setBusy(false);
  }

  return (
    <Modal visible={Boolean(target)} transparent animationType="fade" onRequestClose={onClose}>
      <Pressable style={styles.backdrop} onPress={onClose}>
        <Pressable style={[styles.sheet, { backgroundColor: theme.background }]} onPress={() => {}}>
          <T size={18} weight="700">
            {target?.title}: {target?.reasons[0]?.startsWith('Showing') ? 'cover details' : 'no cover found'}
          </T>
          <View style={{ gap: Spacing.one }}>
            {target?.reasons.length ? (
              target.reasons.map((r) => (
                <T key={r} size={13} secondary>
                  • {r}
                </T>
              ))
            ) : (
              <T size={13} secondary>
                This volume has no ISBN or cover link saved, so there was nothing to look up.
              </T>
            )}
          </View>
          <T size={14}>Fix it: type the ISBN from the back of the book, or paste a link to a cover image.</T>
          <Field label="ISBN" value={isbn} onChangeText={setIsbn} keyboardType="number-pad" placeholder="978…" />
          <Field
            label="Cover image link (optional)"
            value={link}
            onChangeText={setLink}
            autoCapitalize="none"
            keyboardType="url"
            placeholder="https://…"
          />
          <ErrorText error={error} />
          <Button label="Save" onPress={save} busy={busy} />
          <Button label="Cancel" kind="secondary" onPress={onClose} />
        </Pressable>
      </Pressable>
    </Modal>
  );
}

const styles = StyleSheet.create({
  backdrop: { flex: 1, backgroundColor: 'rgba(0,0,0,0.45)', justifyContent: 'center', padding: Spacing.three },
  sheet: {
    borderRadius: 16,
    padding: Spacing.four,
    gap: Spacing.three,
    maxWidth: 520,
    width: '100%',
    alignSelf: 'center',
  },
});
