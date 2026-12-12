import { Image } from 'expo-image';
import { useEffect, useRef, useState } from 'react';
import { Platform, Pressable, StyleSheet, View } from 'react-native';

import { T } from '@/components/ui';
import { isPlaceholderCover } from '@/lib/covers';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { EDITION_LABEL, isCollected, type VolumeState } from '@/lib/collection';

export type GridVolume = {
  id: string;
  number: number;
  edition: string;
  /** "Vol. 3", or "Vols. 1–2" for an omnibus. */
  label: string;
  /** Second line under the label, e.g. "Omnibus 1". */
  sublabel?: string | null;
  state: VolumeState;
  /** Owned because an owned omnibus collects it. */
  viaOmnibus?: boolean;
  read: boolean;
  wishlist: boolean;
  preordered: boolean;
  /** Word on the numbered stand-in tile; defaults to "Vol." or the edition's name. */
  coverKind?: string;
  /** Cover images to try, best first. */
  covers: string[];
  /** Release date shown on upcoming volumes, e.g. "Mar 3, 2027". */
  dateLabel?: string | null;
};

const STATE_LABEL: Record<VolumeState, string> = {
  owned: 'Owned',
  'missing-gap': 'Missing',
  missing: 'Missing',
  upcoming: 'Upcoming',
  optional: 'Not owned',
};

const TILE_WIDTH = scale(104);

// Some cover services refuse requests that don't look like a browser. The phone app's
// image loader has its own user agent, so send a browser one (the web sends its own).
const BROWSER_UA =
  'Mozilla/5.0 (Linux; Android 14) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Mobile Safari/537.36';
const coverSource = (uri: string) => (Platform.OS === 'web' ? uri : { uri, headers: { 'User-Agent': BROWSER_UA } });

const hostOf = (url: string) => url.replace(/^https?:\/\//, '').split('/')[0];

/** Tries each cover source in turn and falls back to a plain numbered card. */
function VolumeCover({
  sources,
  number,
  kind,
  color,
  dim,
  onWhy,
  onStatus,
}: {
  /** Receives what the cover is doing (source, load result), shown on a long press. */
  onStatus?: (lines: string[]) => void;
  /** Opens the fix sheet with the reasons each source was skipped. */
  onWhy?: (reasons: string[]) => void;
  sources: string[];
  number: number;
  /** "Vol." or the edition line's name. */
  kind: string;
  color: string;
  dim: boolean;
}) {
  const theme = useTheme();
  const [index, setIndex] = useState(0);
  // A source is shown only once it has loaded as a real cover, so stand-ins never flash.
  const [shown, setShown] = useState<string | null>(null);
  // Why each source was skipped, shown when you tap "Why no cover?" (helps track down gaps).
  const [skipped, setSkipped] = useState<string[]>([]);
  const [loadedSize, setLoadedSize] = useState<string | null>(null);
  const src = sources[index];
  // Covers saved by the alert job were checked on the server: no size check needed.
  const verified = Boolean(src?.includes('/storage/v1/object/public/covers/'));
  const next = (why: string) => {
    setSkipped((s) => [...s, `${hostOf(src)}: ${why}`]);
    setIndex((i) => i + 1);
  };
  // A source that neither loads nor fails (seen on some phones) mustn't block the rest.
  useEffect(() => {
    if (!src || shown === src) return;
    const t = setTimeout(() => {
      setSkipped((s) => [...s, `${hostOf(src)}: no answer after 10 seconds`]);
      setIndex((i) => i + 1);
    }, 10000);
    return () => clearTimeout(t);
  }, [src, shown]);
  useEffect(() => {
    onStatus?.([
      src
        ? `${shown === src ? 'Showing' : 'Loading'} ${index + 1} of ${sources.length}: ${src}`
        : `None of the ${sources.length} sources had a cover`,
      ...(shown === src && loadedSize ? [`Loaded picture: ${loadedSize}`] : []),
      ...skipped,
    ]);
  }, [onStatus, src, shown, index, sources.length, loadedSize, skipped]);
  const numbered = (
    <View style={[StyleSheet.absoluteFill, styles.placeholder, { opacity: dim ? 0.6 : 1 }]}>
      <T size={12} weight="600" color={theme.textSecondary}>
        {kind}
      </T>
      <T size={30} weight="700" color={theme.textSecondary}>
        {number}
      </T>
    </View>
  );
  return (
    <View style={[styles.cover, { backgroundColor: color }]}>
      {shown !== src ? numbered : null}
      {src ? (
        <Image
          key={src}
          source={coverSource(src)}
          // Decode at full size, so the size check below sees the image's real dimensions.
          allowDownscaling={false}
          style={[StyleSheet.absoluteFill, { opacity: shown === src ? (dim ? 0.38 : 1) : 0 }]}
          contentFit="cover"
          transition={120}
          recyclingKey={src}
          onError={(e) => next(e.error || 'failed to load')}
          onLoad={(e) => {
            setLoadedSize(`${e.source.width}x${e.source.height}`);
            if (!verified && isPlaceholderCover(src, e.source.width, e.source.height)) {
              next(`"no cover" stand-in (${e.source.width}x${e.source.height})`);
            } else setShown(src);
          }}
        />
      ) : null}
      {!src && onWhy ? (
        <Pressable onPress={() => onWhy(skipped)} style={styles.why} accessibilityRole="button">
          <T size={10} color={theme.textSecondary}>
            Why no cover?
          </T>
        </Pressable>
      ) : null}
    </View>
  );
}

export function VolumeGrid({
  volumes,
  onPressCover,
  onToggleRead,
  onFixCover,
}: {
  volumes: GridVolume[];
  onPressCover: (v: GridVolume) => void;
  onToggleRead: (v: GridVolume) => void;
  /** Called from "Why no cover?" with the reasons, to let you add an ISBN or image link. */
  onFixCover?: (v: GridVolume, reasons: string[]) => void;
}) {
  const theme = useTheme();
  // What each cover is doing, for the long-press details.
  const status = useRef(new Map<string, string[]>());

  return (
    <View style={styles.grid}>
      {volumes.map((v) => {
        const tone =
          v.state === 'owned'
            ? theme.owned
            : v.state === 'missing-gap'
              ? theme.gap
              : v.state === 'missing'
                ? theme.missing
                : theme.textSecondary;
        const extra = v.preordered ? 'Preordered' : v.wishlist ? 'Wishlist' : null;
        const label =
          v.state === 'upcoming' && v.dateLabel ? v.dateLabel : v.viaOmnibus ? 'In omnibus' : STATE_LABEL[v.state];
        return (
          <View key={v.id} style={styles.tile}>
            <Pressable
              accessibilityRole="checkbox"
              accessibilityState={{
                checked: v.state === 'upcoming' ? v.preordered : v.state === 'owned',
              }}
              accessibilityLabel={`${isCollected(v.edition) ? `${EDITION_LABEL[v.edition]} ${v.number}` : `Volume ${v.number}`}, ${v.viaOmnibus ? 'Owned in omnibus' : STATE_LABEL[v.state]}${v.dateLabel ? ` ${v.dateLabel}` : ''}${v.preordered ? ', preordered' : ''}`}
              accessibilityHint={
                v.state === 'upcoming'
                  ? 'Toggles preordered'
                  : v.state === 'owned'
                    ? 'Removes it from your collection'
                    : 'Adds it to your collection'
              }
              onPress={() => onPressCover(v)}
              // Long press: show what this cover loaded and let you fix it.
              onLongPress={onFixCover ? () => onFixCover(v, status.current.get(v.id) ?? []) : undefined}
              style={({ pressed, hovered }: { pressed: boolean; hovered?: boolean }) => ({
                opacity: pressed ? 0.7 : 1,
                transform: [{ scale: hovered ? 1.03 : 1 }],
              })}
            >
              <View
                style={[
                  styles.frame,
                  {
                    borderColor: v.state === 'owned' ? 'transparent' : tone,
                    borderWidth: v.state === 'missing-gap' ? 2.5 : v.state === 'owned' ? 0 : 1.5,
                    borderStyle: v.state === 'upcoming' ? 'dashed' : 'solid',
                    margin: v.state === 'missing-gap' ? 0.5 : v.state === 'owned' ? 3 : 1.5,
                  },
                ]}
              >
                <VolumeCover
                  sources={v.covers}
                  number={v.number}
                  kind={v.coverKind ?? (isCollected(v.edition) ? (EDITION_LABEL[v.edition] ?? 'Edition') : 'Vol.')}
                  color={theme.backgroundSelected}
                  dim={v.state !== 'owned'}
                  onWhy={onFixCover ? (reasons) => onFixCover(v, reasons) : undefined}
                  onStatus={(lines) => status.current.set(v.id, lines)}
                />
                {/* Owned check, top left */}
                {v.state === 'owned' ? (
                  <View style={[styles.check, styles.topLeft, { backgroundColor: theme.owned }]}>
                    <T size={12} weight="700" color="#fff">
                      ✓
                    </T>
                  </View>
                ) : null}
                {extra ? (
                  <View style={[styles.badge, styles.bottomLeft, { backgroundColor: 'rgba(0,0,0,0.65)' }]}>
                    <T size={10} weight="600" color="#fff">
                      {extra}
                    </T>
                  </View>
                ) : null}
              </View>
              <T size={13} weight="700" style={{ marginTop: 4 }}>
                {v.label}
              </T>
              {v.sublabel ? (
                <T size={11} secondary numberOfLines={1}>
                  {v.sublabel}
                </T>
              ) : null}
              <T size={11} weight="600" color={tone} numberOfLines={1}>
                {label}
              </T>
            </Pressable>
            {v.state !== 'upcoming' ? (
              <Pressable
                accessibilityRole="checkbox"
                accessibilityState={{ checked: v.read }}
                accessibilityLabel={`${isCollected(v.edition) ? `${EDITION_LABEL[v.edition]} ${v.number}` : `Volume ${v.number}`} read`}
                onPress={() => onToggleRead(v)}
                style={({ pressed }) => [
                  styles.readButton,
                  {
                    backgroundColor: v.read ? theme.accent : 'transparent',
                    borderColor: v.read ? theme.accent : theme.border,
                    opacity: pressed ? 0.7 : 1,
                  },
                ]}
              >
                <T size={11} weight="600" color={v.read ? theme.accentText : theme.textSecondary}>
                  {v.read ? '✓ Read' : 'Mark read'}
                </T>
              </Pressable>
            ) : null}
          </View>
        );
      })}
    </View>
  );
}

export function GridLegend() {
  const theme = useTheme();
  const item = (label: string, color: string, dashed = false) => (
    <View style={{ flexDirection: 'row', alignItems: 'center', gap: 4 }}>
      <View
        style={{
          width: 12,
          height: 16,
          borderRadius: 2,
          borderColor: color,
          borderWidth: 1.5,
          borderStyle: dashed ? 'dashed' : 'solid',
          backgroundColor: theme.backgroundSelected,
        }}
      />
      <T size={12} secondary>
        {label}
      </T>
    </View>
  );
  return (
    <View style={{ flexDirection: 'row', flexWrap: 'wrap', gap: Spacing.three }}>
      {item('Owned', theme.owned)}
      {item('Missing, gap in shelf', theme.gap)}
      {item('Missing', theme.missing)}
      {item('Upcoming', theme.textSecondary, true)}
    </View>
  );
}

const styles = StyleSheet.create({
  grid: { flexDirection: 'row', flexWrap: 'wrap', gap: scale(Spacing.three) },
  tile: { width: TILE_WIDTH },
  frame: { borderRadius: 8, overflow: 'hidden', alignSelf: 'stretch' },
  cover: { aspectRatio: 2 / 3, width: '100%' },
  placeholder: { alignItems: 'center', justifyContent: 'center' },
  why: { position: 'absolute', bottom: 2, left: 0, right: 0, alignItems: 'center', paddingVertical: 4 },
  badge: {
    position: 'absolute',
    borderRadius: 999,
    paddingHorizontal: 6,
    paddingVertical: 1,
  },
  topLeft: { top: 4, left: 4 },
  check: {
    position: 'absolute',
    width: scale(20),
    height: scale(20),
    borderRadius: scale(10),
    alignItems: 'center',
    justifyContent: 'center',
  },
  topRight: { top: 4, right: 4 },
  bottomLeft: { bottom: 4, left: 4 },
  readButton: {
    marginTop: 4,
    borderWidth: 1,
    borderRadius: 999,
    paddingVertical: 2,
    alignItems: 'center',
  },
});
