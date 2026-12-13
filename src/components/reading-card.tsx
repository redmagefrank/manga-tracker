import { useState } from 'react';
import { Pressable, View } from 'react-native';

import { READING_ORANGE } from '@/components/series-card';
import { Button, Card, T } from '@/components/ui';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import type { SeriesTotals } from '@/lib/collection';

export type ReadingUnit = { id: string; number: number; read: boolean; owned: boolean };

/**
 * Reading progress on the series page: a bar for the owned volumes, a one-tap
 * "Finished Vol. N", and "Read up to…", which marks everything up to the tapped volume read.
 */
export function ReadingCard({
  totals,
  finished,
  units,
  onFinished,
  onReadUpTo,
}: {
  totals: SeriesTotals;
  /** Complete on the shelf and all read: the bar turns green. */
  finished: boolean;
  /** Released volumes on the main shelf, in order. */
  units: ReadingUnit[];
  onFinished: (unit: ReadingUnit) => void;
  onReadUpTo: (upTo: number) => void;
}) {
  const theme = useTheme();
  const [picking, setPicking] = useState(false);
  const [upTo, setUpTo] = useState<number | null>(null);
  if (!units.length) return null;

  const word = totals.unitLabel === 'omnibus' ? 'Omnibus' : 'Vol.';
  const plural = totals.unitLabel === 'omnibus' ? 'omnibuses' : 'volumes';
  const owned = totals.readingOwnedCount;
  const read = totals.ownedReadCount;
  const allRead = owned > 0 && read === owned;
  const next = units.find((u) => u.number === totals.nextToRead) ?? null;
  const unreadOwned = owned - read;
  const pct = owned ? Math.round((read / owned) * 100) : 0;
  const highestRead = units.reduce((max, u) => (u.read && u.number > max ? u.number : max), 0);
  const chosen = upTo ?? highestRead;

  const headline = !owned
    ? `${totals.readCount} read`
    : allRead
      ? `All ${owned} owned ${owned === 1 ? word.toLowerCase().replace('.', '') : plural} read ✓`
      : `Read ${read} of ${owned} owned ${plural}`;

  return (
    <Card>
      <T size={18} weight="700">
        Reading
      </T>
      <T weight="600">{headline}</T>
      {owned ? (
        <View
          style={{ height: scale(10), borderRadius: 5, overflow: 'hidden', backgroundColor: theme.backgroundSelected }}
        >
          <View style={{ width: `${pct}%`, height: '100%', backgroundColor: finished ? theme.owned : READING_ORANGE }} />
        </View>
      ) : null}
      {next || unreadOwned > 0 ? (
        <T size={13} secondary>
          {[
            next ? `Next up: ${word} ${next.number}${next.owned ? '' : " (you don't own it yet)"}` : null,
            unreadOwned > 0 ? `${unreadOwned} unread on your shelf` : null,
          ]
            .filter(Boolean)
            .join(' · ')}
        </T>
      ) : null}
      {!picking ? (
        <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two }}>
          {next ? <Button label={`✓ Finished ${word} ${next.number}`} onPress={() => onFinished(next)} /> : null}
          <Button
            kind="secondary"
            label="Read up to…"
            onPress={() => {
              setUpTo(null);
              setPicking(true);
            }}
          />
        </View>
      ) : (
        <View style={{ gap: Spacing.two }}>
          <T size={13} secondary>
            Tap the last {word === 'Vol.' ? 'volume' : 'omnibus'} you&apos;ve read.
          </T>
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: scale(6) }}>
            {units.map((u) => {
              const on = u.number <= chosen;
              const changing = on !== u.read;
              return (
                <Pressable
                  key={u.id}
                  accessibilityRole="button"
                  accessibilityLabel={`Read up to ${word} ${u.number}`}
                  onPress={() => setUpTo(u.number === chosen ? u.number - 1 : u.number)}
                  style={{
                    minWidth: scale(38),
                    height: scale(38),
                    paddingHorizontal: 4,
                    borderRadius: 8,
                    borderWidth: changing ? 3 : 1.5,
                    borderColor: changing ? '#F59E0B' : on ? theme.accent : theme.border,
                    backgroundColor: on ? theme.accent : 'transparent',
                    alignItems: 'center',
                    justifyContent: 'center',
                  }}
                >
                  <T size={13} weight="600" color={on ? theme.accentText : theme.text}>
                    {u.number}
                  </T>
                </Pressable>
              );
            })}
          </View>
          <T size={12} secondary>
            {chosen > 0
              ? `${word === 'Vol.' ? 'Volumes' : 'Omnibuses'} ${units[0].number === chosen ? chosen : `${units[0].number}–${chosen}`} will be marked read${chosen < units[units.length - 1].number ? ' and the rest unread' : ''}.`
              : 'Nothing will be marked read.'}
          </T>
          <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.two }}>
            <Button
              label={
                chosen > 0
                  ? `Mark ${units[0].number === chosen ? chosen : `${units[0].number}–${chosen}`} read`
                  : 'Mark none read'
              }
              onPress={() => {
                onReadUpTo(chosen);
                setPicking(false);
              }}
            />
            <Button kind="secondary" label="Cancel" onPress={() => setPicking(false)} />
          </View>
        </View>
      )}
    </Card>
  );
}
