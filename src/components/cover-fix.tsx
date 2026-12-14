// "Why no cover?" sheet: says why no cover was found for a volume, shows every picture the
// sources have for it so you can pick the right one in one tap, and lets you add the ISBN from
// the back of the book, or a link to a cover image, to fix it yourself.

import { isbn13 } from '@shared/volume-parse.ts';
import { Image } from 'expo-image';
import { useState } from 'react';
import { Modal, Pressable, ScrollView, StyleSheet, View } from 'react-native';

import { Button, ErrorText, Field, T } from '@/components/ui';
import { Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { coverSource, isPlaceholderCover } from '@/lib/covers';
import { fixVolumeCover } from '@/lib/data';

export type CoverFixTarget = {
  volumeId: string;
  title: string;
  reasons: string[];
  /** Every picture the sources have for this volume (publishers, Google Books, Open Library). */
  options?: string[];
};

/** "Amazon", "Google Books"… for the label under a picture. */
function sourceName(url: string): string {
  if (url.includes('media-amazon.com')) return url.includes('_SCLZ') ? 'Amazon (small)' : 'Amazon';
  if (url.includes('penguinrandomhouse.com')) return 'Penguin RH';
  if (url.includes('books.google') || url.includes('googleusercontent')) return 'Google Books';
  if (url.includes('openlibrary.org')) return 'Open Library';
  return 'Saved link';
}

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
  // Pictures that failed to load or are a "no cover" stand-in are hidden.
  const [hidden, setHidden] = useState<Set<string>>(new Set());
  const hide = (u: string) => setHidden((h) => new Set(h).add(u));

  async function pick(url: string) {
    setBusy(true);
    setError(null);
    try {
      await fixVolumeCover(target!.volumeId, null, url);
      onSaved();
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    }
    setBusy(false);
  }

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
          {target?.options?.some((u) => !hidden.has(u)) ? (
            <View style={{ gap: Spacing.two }}>
              <T size={14} weight="600">
                Pick the right picture
              </T>
              <ScrollView horizontal showsHorizontalScrollIndicator={false} contentContainerStyle={{ gap: 10 }}>
                {target.options
                  .filter((u) => !hidden.has(u))
                  .map((u) => (
                    <Pressable
                      key={u}
                      accessibilityRole="button"
                      accessibilityLabel={`Use the ${sourceName(u)} picture`}
                      disabled={busy}
                      onPress={() => void pick(u)}
                      style={({ pressed }) => ({ width: 84, gap: 4, opacity: pressed || busy ? 0.6 : 1 })}
                    >
                      <Image
                        source={coverSource(u)}
                        contentFit="cover"
                        style={{ width: 84, height: 126, borderRadius: 6, backgroundColor: theme.backgroundSelected }}
                        onLoad={(e) => {
                          if (isPlaceholderCover(u, e.source.width, e.source.height)) hide(u);
                        }}
                        onError={() => hide(u)}
                      />
                      <T size={11} secondary numberOfLines={1}>
                        {sourceName(u)}
                      </T>
                    </Pressable>
                  ))}
              </ScrollView>
              <T size={12} secondary>
                Tap one to use it for everyone. It stays unless you change it again.
              </T>
            </View>
          ) : null}
          <T size={14}>Or type the ISBN from the back of the book, or paste a link to a cover image.</T>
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
