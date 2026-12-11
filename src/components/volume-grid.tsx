import { Pressable, StyleSheet, View } from 'react-native';

import { T } from '@/components/ui';
import { Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import type { VolumeState } from '@/lib/collection';

export type GridVolume = {
  id: string;
  number: number;
  edition: string;
  state: VolumeState;
  read: boolean;
  wishlist: boolean;
  preordered: boolean;
  chaptersRead: boolean;
  /** Release date shown on upcoming volumes, e.g. "Mar 3". */
  dateLabel?: string | null;
};

const STATE_LABEL: Record<VolumeState, string> = {
  owned: 'Owned',
  'missing-gap': 'Missing',
  missing: 'Missing',
  upcoming: 'Upcoming',
};

export function VolumeGrid({
  volumes,
  selected,
  onToggle,
}: {
  volumes: GridVolume[];
  selected: Set<string>;
  onToggle: (id: string) => void;
}) {
  const theme = useTheme();

  return (
    <View style={styles.grid}>
      {volumes.map((v) => {
        const isSel = selected.has(v.id);
        const tone =
          v.state === 'owned'
            ? { bg: theme.ownedSoft, fg: theme.owned, border: theme.owned }
            : v.state === 'missing-gap'
              ? { bg: theme.gapSoft, fg: theme.gap, border: theme.gap }
              : v.state === 'missing'
                ? { bg: theme.missingSoft, fg: theme.missing, border: theme.missing }
                : { bg: 'transparent', fg: theme.textSecondary, border: theme.border };
        const extra = v.preordered ? 'Preorder' : v.wishlist ? 'Wishlist' : null;
        return (
          <Pressable
            key={v.id}
            accessibilityRole="checkbox"
            accessibilityState={{ checked: isSel }}
            accessibilityLabel={`Volume ${v.number}, ${STATE_LABEL[v.state]}${v.dateLabel ? ` ${v.dateLabel}` : ''}${v.read ? ', read' : ''}`}
            onPress={() => onToggle(v.id)}
            style={({ pressed }) => [
              styles.tile,
              {
                backgroundColor: tone.bg,
                borderColor: isSel ? theme.accent : tone.border,
                borderWidth: isSel ? 3 : v.state === 'missing-gap' ? 2 : 1,
                borderStyle: v.state === 'upcoming' ? 'dashed' : 'solid',
                opacity: pressed ? 0.75 : 1,
              },
            ]}>
            <T size={11} color={tone.fg} weight="600">
              {v.edition === 'standard' ? 'Vol.' : v.edition}
            </T>
            <T size={22} weight="700" color={tone.fg}>{v.number}</T>
            <T size={11} color={tone.fg}>{v.dateLabel ?? STATE_LABEL[v.state]}</T>
            <View style={styles.badges}>
              {v.read ? <Badge label="Read" color={theme.accent} /> : v.chaptersRead ? <Badge label="Read online" color={theme.textSecondary} /> : null}
              {extra ? <Badge label={extra} color={theme.textSecondary} /> : null}
            </View>
          </Pressable>
        );
      })}
    </View>
  );
}

function Badge({ label, color }: { label: string; color: string }) {
  return (
    <View style={[styles.badge, { borderColor: color }]}>
      <T size={10} weight="600" color={color}>{label}</T>
    </View>
  );
}

export function GridLegend() {
  const theme = useTheme();
  const item = (label: string, bg: string, border: string, dashed = false) => (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: 4 }}>
      <View style={{ width: 14, height: 14, borderRadius: 3, backgroundColor: bg, borderColor: border, borderWidth: 1.5, borderStyle: dashed ? 'dashed' : 'solid' }} />
      <T size={12} secondary>{label}</T>
    </View>
  );
  return (
    <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.three }}>
      {item('Owned', theme.ownedSoft, theme.owned)}
      {item('Missing, gap in shelf', theme.gapSoft, theme.gap)}
      {item('Missing', theme.missingSoft, theme.missing)}
      {item('Upcoming', 'transparent', theme.border, true)}
    </View>
  );
}

const styles = StyleSheet.create({
  grid: { flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two },
  tile: { width: 78, minHeight: 104, borderRadius: 8, padding: 6, alignItems: 'center', gap: 1 },
  badges: { gap: 2, marginTop: 2, alignItems: 'center' },
  badge: { borderWidth: 1, borderRadius: 999, paddingHorizontal: 5 },
});
