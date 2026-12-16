import { Image } from 'expo-image';
import { useCallback, useEffect, useRef, useState, type ReactNode } from 'react';
import {
  ActivityIndicator,
  Platform,
  Pressable,
  ScrollView,
  StyleSheet,
  TextInput,
  useWindowDimensions,
  View,
} from 'react-native';

import { SeriesCover } from '@/components/series-cover';
import { T } from '@/components/ui';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';

export type Suggestion = {
  key: string;
  title: string;
  /** The other name that matched the query, shown when it differs from the title. */
  matchedName?: string | null;
  meta?: string;
  coverUrl?: string | null;
  /** Pictures to try in turn (see SeriesCover); used instead of coverUrl when given. */
  covers?: string[];
  coverColor?: string | null;
  tag?: string;
};

type Props = {
  value: string;
  onChangeText: (text: string) => void;
  suggestions: Suggestion[];
  loading?: boolean;
  placeholder?: string;
  /** Section label shown above the first `sectionBreak` suggestions. */
  sections?: { label: string; count: number }[];
  footer?: string;
  onSelect: (s: Suggestion) => void;
  onSubmit: () => void;
  onFooter?: () => void;
};

/** Splits text around the first case-insensitive occurrence of `query`, for bolding. */
function highlight(text: string, query: string, bold: (s: string) => ReactNode): ReactNode {
  const q = query.trim();
  if (!q) return text;
  const i = text.toLowerCase().indexOf(q.toLowerCase());
  if (i < 0) return text;
  return (
    <>
      {text.slice(0, i)}
      {bold(text.slice(i, i + q.length))}
      {text.slice(i + q.length)}
    </>
  );
}

/**
 * A search box with a dropdown of suggestions that updates as you type.
 * Arrow keys move through suggestions, Enter picks the highlighted one
 * (or shows all results), and Escape closes the dropdown.
 */
export function Typeahead({
  value,
  onChangeText,
  suggestions,
  loading,
  placeholder,
  sections,
  footer,
  onSelect,
  onSubmit,
  onFooter,
}: Props) {
  const theme = useTheme();
  const { height } = useWindowDimensions(); // on phones the list fits above the keyboard
  const [open, setOpen] = useState(false);
  const [active, setActive] = useState(-1);
  const blurTimer = useRef<ReturnType<typeof setTimeout> | null>(null);
  const rowRefs = useRef(new Map<number, unknown>());

  // On the web, pressing inside the dropdown (including its scrollbar) would take focus
  // from the search box and close the dropdown. Keep focus in the box; clicks still work.
  const keepFocus = useCallback((node: unknown) => {
    if (Platform.OS !== 'web' || !node) return;
    (node as HTMLElement).addEventListener('mousedown', (e) => e.preventDefault());
  }, []);

  // Keep the highlighted row visible when moving through a long list with the arrow keys.
  useEffect(() => {
    if (Platform.OS !== 'web' || active < 0) return;
    const el = rowRefs.current.get(active) as unknown as HTMLElement | null | undefined;
    el?.scrollIntoView?.({ block: 'nearest' });
  }, [active]);

  useEffect(
    () => () => {
      if (blurTimer.current) clearTimeout(blurTimer.current);
    },
    [],
  );

  const showDropdown = open && value.trim().length >= 2 && (suggestions.length > 0 || loading);
  const rows = suggestions.length + (footer ? 1 : 0);

  function choose(index: number) {
    if (index >= 0 && index < suggestions.length) {
      onSelect(suggestions[index]);
      setOpen(false);
    } else if (footer && index === suggestions.length) {
      onFooter?.();
      setOpen(false);
    }
  }

  function onKeyPress(e: { nativeEvent: { key: string }; preventDefault?: () => void }) {
    const key = e.nativeEvent.key;
    if (key === 'ArrowDown') {
      e.preventDefault?.();
      setOpen(true);
      setActive((i) => (rows ? (i + 1) % rows : -1));
    } else if (key === 'ArrowUp') {
      e.preventDefault?.();
      setActive((i) => (rows ? (i <= 0 ? rows - 1 : i - 1) : -1));
    } else if (key === 'Escape') {
      setOpen(false);
      setActive(-1);
    }
  }

  const sectionStarts = new Map<number, string>();
  if (sections) {
    let at = 0;
    for (const s of sections) {
      if (s.count > 0) sectionStarts.set(at, s.label);
      at += s.count;
    }
  }

  return (
    <View style={styles.wrap}>
      <View
        style={[
          styles.inputRow,
          { borderColor: showDropdown ? theme.accent : theme.border, backgroundColor: theme.backgroundElement },
        ]}
      >
        <TextInput
          autoFocus
          value={value}
          placeholder={placeholder}
          placeholderTextColor={theme.textSecondary}
          autoCorrect={false}
          autoCapitalize="none"
          returnKeyType="search"
          accessibilityRole="search"
          aria-expanded={Boolean(showDropdown)}
          aria-autocomplete="list"
          onChangeText={(t) => {
            onChangeText(t);
            setOpen(true);
            setActive(-1);
          }}
          onFocus={() => {
            if (blurTimer.current) clearTimeout(blurTimer.current);
            setOpen(true);
          }}
          // Let a click on a suggestion land before the dropdown closes.
          onBlur={() => {
            blurTimer.current = setTimeout(() => setOpen(false), 200);
          }}
          onKeyPress={onKeyPress}
          onSubmitEditing={() => {
            if (active >= 0) choose(active);
            else {
              setOpen(false);
              onSubmit();
            }
          }}
          style={[styles.input, { color: theme.text }]}
        />
        {loading ? <ActivityIndicator size="small" /> : null}
      </View>

      {showDropdown ? (
        <View
          ref={keepFocus}
          accessibilityRole="list"
          style={[
            styles.dropdown,
            // On phones the list sits in the page flow: Android only delivers touches inside a
            // view's parent, so a list hanging below the search box couldn't be scrolled.
            Platform.OS !== 'web' && styles.dropdownInFlow,
            { backgroundColor: theme.background, borderColor: theme.border },
            Platform.OS === 'web' ? ({ boxShadow: '0 8px 24px rgba(0,0,0,0.18)' } as object) : styles.nativeShadow,
          ]}
        >
          <ScrollView
            style={[styles.list, Platform.OS !== 'web' && { maxHeight: Math.round(height * 0.45) }]}
            keyboardShouldPersistTaps="handled"
            nestedScrollEnabled
            showsVerticalScrollIndicator
            persistentScrollbar
          >
            {suggestions.map((s, i) => (
              <View key={s.key} ref={(r) => void rowRefs.current.set(i, r)}>
                {sectionStarts.has(i) ? (
                  <T size={11} weight="600" secondary style={styles.section}>
                    {sectionStarts.get(i)!.toUpperCase()}
                  </T>
                ) : null}
                <Pressable
                  accessibilityRole="button"
                  onHoverIn={() => setActive(i)}
                  onPress={() => choose(i)}
                  style={[styles.row, { backgroundColor: active === i ? theme.backgroundSelected : 'transparent' }]}
                >
                  <View style={[styles.thumb, { backgroundColor: s.coverColor ?? theme.backgroundElement }]}>
                    {s.covers ? (
                      <SeriesCover sources={s.covers} />
                    ) : s.coverUrl ? (
                      <Image source={s.coverUrl} style={{ flex: 1 }} contentFit="cover" />
                    ) : null}
                  </View>
                  <View style={{ flex: 1 }}>
                    <T size={15} weight="500" numberOfLines={1}>
                      {highlight(s.title, value, (b) => (
                        <T size={15} weight="700">
                          {b}
                        </T>
                      ))}
                    </T>
                    {s.matchedName && s.matchedName.toLowerCase() !== s.title.toLowerCase() ? (
                      <T size={12} secondary numberOfLines={1}>
                        {highlight(s.matchedName, value, (b) => (
                          <T size={12} weight="700" secondary>
                            {b}
                          </T>
                        ))}
                      </T>
                    ) : null}
                    {s.meta ? (
                      <T size={11} secondary numberOfLines={1}>
                        {s.meta}
                      </T>
                    ) : null}
                  </View>
                  {s.tag ? (
                    <View style={[styles.tag, { borderColor: theme.owned }]}>
                      <T size={11} weight="600" color={theme.owned}>
                        {s.tag}
                      </T>
                    </View>
                  ) : null}
                </Pressable>
              </View>
            ))}
          </ScrollView>
          {footer ? (
            <Pressable
              accessibilityRole="button"
              onHoverIn={() => setActive(suggestions.length)}
              onPress={() => choose(suggestions.length)}
              style={[
                styles.footer,
                {
                  borderTopColor: theme.border,
                  backgroundColor: active === suggestions.length ? theme.backgroundSelected : 'transparent',
                },
              ]}
            >
              <T size={13} weight="600" color={theme.accent}>
                {footer}
              </T>
            </Pressable>
          ) : null}
        </View>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  wrap: { position: 'relative', zIndex: 10 },
  inputRow: { flexDirection: 'row', alignItems: 'center', borderWidth: 1, borderRadius: 10, paddingHorizontal: 12 },
  input: { flex: 1, fontSize: scale(16), paddingVertical: scale(10), outlineStyle: 'none' } as object,
  dropdown: {
    position: 'absolute',
    top: '100%',
    left: 0,
    right: 0,
    marginTop: 4,
    borderWidth: 1,
    borderRadius: 10,
    paddingVertical: 4,
    overflow: 'hidden',
  },
  dropdownInFlow: { position: 'relative', top: undefined },
  // Rows scroll; the "See all" footer stays pinned below them.
  list: { maxHeight: scale(420) },
  nativeShadow: {
    shadowColor: '#000',
    shadowOpacity: 0.18,
    shadowRadius: 12,
    shadowOffset: { width: 0, height: 6 },
    elevation: 8,
  },
  section: { paddingHorizontal: 12, paddingTop: 8, paddingBottom: 2, letterSpacing: 0.5 },
  row: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: scale(Spacing.two + 2),
    paddingHorizontal: scale(12),
    paddingVertical: scale(6),
  },
  thumb: { width: scale(34), height: scale(51), borderRadius: 4, overflow: 'hidden' },
  tag: { borderWidth: 1, borderRadius: 999, paddingHorizontal: 8, paddingVertical: 1 },
  footer: { paddingHorizontal: 12, paddingVertical: 10, borderTopWidth: 1, marginTop: 4 },
});
