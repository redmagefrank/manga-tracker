// "Filter & sort": one button (with a count of the filters in use) that opens a sheet of
// choices, instead of rows of chips taking up the top of the screen.

import { useState } from 'react';
import { Modal, Pressable, ScrollView, StyleSheet, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { Button, Chip, T } from '@/components/ui';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';

export type SheetOption = { key: string; label: string };
export type SheetSection = {
  title: string;
  options: SheetOption[];
  /** The chosen options' keys (one for a pick-one section). */
  selected: string[];
  onPress: (key: string) => void;
  /** A short line under the title. */
  hint?: string;
  /** Long lists start folded away; the header shows what's picked in them. */
  collapsible?: boolean;
};

export function FilterButton({
  sections,
  activeCount,
  summary,
  onReset,
}: {
  sections: SheetSection[];
  /** Filters in use (not counting the sort), shown on the button. */
  activeCount: number;
  /** What's in effect, under the button: "Sorted by Title · 2 filters". */
  summary?: string;
  onReset: () => void;
}) {
  const theme = useTheme();
  const insets = useSafeAreaInsets();
  const [open, setOpen] = useState(false);

  return (
    <>
      <View style={{ flexDirection: 'row', alignItems: 'center', gap: Spacing.three }}>
        <Pressable
          onPress={() => setOpen(true)}
          accessibilityRole="button"
          style={({ pressed }) => [
            styles.button,
            {
              borderColor: activeCount ? theme.accent : theme.border,
              backgroundColor: theme.backgroundElement,
              opacity: pressed ? 0.7 : 1,
            },
          ]}
        >
          <T size={15} weight="600" color={activeCount ? theme.accent : theme.text}>
            ⚙ Filter & sort
          </T>
          {activeCount ? (
            <View style={[styles.badge, { backgroundColor: theme.accent }]}>
              <T size={12} weight="700" color="#fff">
                {activeCount}
              </T>
            </View>
          ) : null}
        </Pressable>
        {summary ? (
          <T size={13} secondary style={{ flex: 1 }} numberOfLines={2}>
            {summary}
          </T>
        ) : null}
      </View>

      <Modal visible={open} transparent animationType="slide" onRequestClose={() => setOpen(false)}>
        <Pressable style={styles.backdrop} onPress={() => setOpen(false)}>
          <Pressable
            onPress={() => {}}
            style={[styles.sheet, { backgroundColor: theme.background, paddingBottom: insets.bottom + Spacing.three }]}
          >
            <View style={styles.header}>
              <T size={18} weight="700">
                Filter & sort
              </T>
              <Pressable onPress={onReset} accessibilityRole="button" hitSlop={10}>
                <T size={15} color={theme.accent}>
                  Reset
                </T>
              </Pressable>
            </View>
            <ScrollView contentContainerStyle={{ gap: Spacing.four, paddingBottom: Spacing.three }}>
              {sections.map((s) => (
                <Section key={s.title} section={s} />
              ))}
            </ScrollView>
            <Button label="Done" onPress={() => setOpen(false)} />
          </Pressable>
        </Pressable>
      </Modal>
    </>
  );
}

function Section({ section: s }: { section: SheetSection }) {
  const theme = useTheme();
  const [open, setOpen] = useState(!s.collapsible);
  // What's picked here, shown on a folded header ("Seinen"); "Any" counts as nothing.
  const picked = s.options.filter((o) => s.selected.includes(o.key) && o.key !== 'any');
  const chips = (
    <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two }}>
      {s.options.map((o) => (
        <Chip key={o.key} label={o.label} selected={s.selected.includes(o.key)} onPress={() => s.onPress(o.key)} />
      ))}
    </View>
  );
  if (!s.collapsible) {
    return (
      <View style={{ gap: Spacing.two }}>
        <T size={14} weight="600" secondary>
          {s.title}
        </T>
        {s.hint ? (
          <T size={12} secondary>
            {s.hint}
          </T>
        ) : null}
        {chips}
      </View>
    );
  }
  return (
    <View style={{ gap: Spacing.two }}>
      <Pressable
        onPress={() => setOpen((o) => !o)}
        accessibilityRole="button"
        accessibilityState={{ expanded: open }}
        style={[styles.fold, { borderColor: theme.border }]}
      >
        <T size={14} weight="600" secondary>
          {open ? '▾' : '▸'} {s.title}
        </T>
        <T
          size={13}
          color={picked.length ? theme.accent : theme.textSecondary}
          numberOfLines={1}
          style={{ flex: 1, textAlign: 'right' }}
        >
          {picked.length
            ? `${picked[0].label.replace(/ \(\d+\)$/, '')}${picked.length > 1 ? ` +${picked.length - 1}` : ''}`
            : `${s.options.filter((o) => o.key !== 'any').length} choices`}
        </T>
      </Pressable>
      {open ? chips : null}
    </View>
  );
}

const styles = StyleSheet.create({
  fold: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: Spacing.three,
    paddingVertical: Spacing.two,
    borderBottomWidth: StyleSheet.hairlineWidth,
  },
  button: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: Spacing.two,
    borderWidth: 1,
    borderRadius: 999,
    paddingHorizontal: scale(14),
    paddingVertical: scale(8),
  },
  badge: {
    minWidth: scale(20),
    height: scale(20),
    borderRadius: 999,
    alignItems: 'center',
    justifyContent: 'center',
    paddingHorizontal: 5,
  },
  backdrop: { flex: 1, backgroundColor: 'rgba(0,0,0,0.3)', justifyContent: 'flex-end' },
  sheet: {
    maxHeight: '85%',
    borderTopLeftRadius: 16,
    borderTopRightRadius: 16,
    padding: Spacing.four,
    gap: Spacing.three,
  },
  header: { flexDirection: 'row', justifyContent: 'space-between', alignItems: 'center' },
});
