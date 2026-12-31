// Tips & symbols: what the marks on the covers mean, and a few things that are easy to miss.

import type { ReactNode } from 'react';
import { View } from 'react-native';

import { Card, Label, Screen, T } from '@/components/ui';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { canScan } from '@/lib/scanner';

function Pill({ color, text, dark = false }: { color: string; text: string; dark?: boolean }) {
  return (
    <View style={{ backgroundColor: color, borderRadius: 999, paddingHorizontal: scale(8), paddingVertical: scale(2) }}>
      <T size={12} weight="700" color={dark ? '#17171F' : '#fff'}>
        {text}
      </T>
    </View>
  );
}

function Dot({ color, children, dim = false }: { color: string; children: ReactNode; dim?: boolean }) {
  return (
    <View
      style={{
        width: scale(26),
        height: scale(26),
        borderRadius: 999,
        backgroundColor: color,
        alignItems: 'center',
        justifyContent: 'center',
      }}
    >
      <View style={{ opacity: dim ? 0.45 : 1 }}>{children}</View>
    </View>
  );
}

function Bar({ color, part }: { color: string; part: number }) {
  return (
    <View style={{ width: scale(56), height: scale(9), borderRadius: 3, backgroundColor: 'rgba(255,255,255,0.12)' }}>
      <View style={{ width: `${part * 100}%`, height: '100%', borderRadius: 3, backgroundColor: color }} />
    </View>
  );
}

function SymbolRow({ mark, title, detail }: { mark: ReactNode; title: string; detail: string }) {
  return (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: scale(14) }}>
      <View style={{ width: scale(92), alignItems: 'center' }}>{mark}</View>
      <View style={{ flex: 1 }}>
        <T size={15} weight="600">
          {title}
        </T>
        <T size={13} secondary>
          {detail}
        </T>
      </View>
    </View>
  );
}

function Tip({ icon, title, detail }: { icon: string; title: string; detail: string }) {
  return (
    <View style={{ flexDirection: 'row', gap: scale(12) }}>
      <T size={18}>{icon}</T>
      <View style={{ flex: 1 }}>
        <T size={15} weight="600">
          {title}
        </T>
        <T size={13} secondary>
          {detail}
        </T>
      </View>
    </View>
  );
}

export default function Tips() {
  const theme = useTheme();
  const gap = scale(Spacing.three);
  const check = (
    <T size={14} weight="700" color="#fff" style={{ lineHeight: scale(17) }}>
      ✓
    </T>
  );
  const book = (
    <T size={13} style={{ lineHeight: scale(16) }}>
      📖
    </T>
  );
  return (
    <Screen>
      <View style={{ gap }}>
        <Label>Symbols on the covers</Label>
        <Card style={{ gap }}>
          <SymbolRow
            mark={<Pill color={theme.missing} text="2 missing" />}
            title="Missing volumes"
            detail="Released volumes you don't own yet."
          />
          <SymbolRow
            mark={<Dot color={theme.caughtUp}>{check}</Dot>}
            title="Own everything out"
            detail="You own every volume released so far; more are coming."
          />
          <SymbolRow
            mark={<Dot color={theme.complete}>{check}</Dot>}
            title="Complete"
            detail="The series is finished and you own every volume."
          />
          <SymbolRow
            mark={<Dot color={theme.reading}>{book}</Dot>}
            title="Read everything you own"
            detail="Lit up once every volume on your shelf is read."
          />
          <SymbolRow
            mark={
              <Dot color="rgba(255,255,255,0.12)" dim>
                {book}
              </Dot>
            }
            title="Still reading"
            detail="You have unread volumes on your shelf."
          />
          <SymbolRow
            mark={<Pill color={theme.gold} text="NEW" dark />}
            title="New release"
            detail="A volume came out in the last 14 days."
          />
          <SymbolRow
            mark={<Bar color={theme.reading} part={0.6} />}
            title="Reading bar"
            detail="How much of what you own you've read."
          />
          <SymbolRow
            mark={<Bar color={theme.complete} part={1} />}
            title="All done"
            detail="Complete on your shelf and every volume read."
          />
        </Card>

        <Label style={{ marginTop: scale(Spacing.two) }}>Tips</Label>
        <Card style={{ gap }}>
          <Tip
            icon="👆"
            title="Press and hold a cover"
            detail="See a volume's cover large. Wrong or poor picture? Tap Report this cover and it gets fixed for everyone."
          />
          <Tip
            icon="🔍"
            title="Find a series fast"
            detail="The magnifier on My Manga filters by any title: English, romaji or Japanese."
          />
          {canScan() ? (
            <Tip
              icon="📷"
              title="Scan a book"
              detail="The barcode button on My Manga tells you if you already own a book, or marks a whole stack as owned."
            />
          ) : null}
          <Tip
            icon="⚙"
            title="Filter & sort"
            detail="Show only new releases, missing volumes, unread ones or series on hiatus, and sort by next release."
          />
          <Tip
            icon="📚"
            title="Shopping list"
            detail="More › Missing volumes lists everything released that you don't have, across all series."
          />
          <Tip
            icon="🔄"
            title="Something's missing?"
            detail="Open the series and tap Refresh volumes. Still wrong? ☰ › Report a bug."
          />
        </Card>
      </View>
    </Screen>
  );
}
