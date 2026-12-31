import { Image } from 'expo-image';
import { useEffect, useRef, useState } from 'react';
import { Modal, Pressable, ScrollView, StyleSheet, useWindowDimensions, View } from 'react-native';

import { Button, T } from '@/components/ui';
import { useOffline, useReconnects } from '@/lib/connection';
import { coverSource, isPlaceholderCover, needsFullSizeDecode } from '@/lib/covers';
import { scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';
import { editionLabel, isCollected, type VolumeState } from '@/lib/collection';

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
  /** The omnibus that collects it ("Omnibus 1"), when viaOmnibus. */
  omnibusLabel?: string;
  read: boolean;
  /** Read because the omnibus that collects it is marked read. */
  readViaOmnibus?: boolean;
  /** You own some of the books that share this volume, not all ("Deluxe 2" of Deluxe 2 and 3). */
  partial?: { owned: string[]; missing: string[] } | null;
  /** An edition whose volumes are all read already: which ones ("vol. 1", "vols. 1–2"). */
  readViaVolumes?: string | null;
  wishlist: boolean;
  preordered: boolean;
  /** Word on the numbered stand-in tile; defaults to "Vol." or the edition's name. */
  coverKind?: string;
  /** Cover images to try, best first. */
  covers: string[];
  /** Release date shown on volumes not known to be out, e.g. "Mar 3, 2027" or "2027". */
  dateLabel?: string | null;
  /** What the book is about, shown with its large cover. */
  description?: string | null;
};

const STATE_LABEL: Record<VolumeState, string> = {
  owned: 'Owned',
  'missing-gap': 'Missing',
  missing: 'Missing',
  upcoming: 'Upcoming',
  unknown: 'Date unknown',
  optional: 'Not owned',
};

const TILE_WIDTH = scale(104);
const GAP = scale(12);
/** The page's and the card's padding on both sides, and the card's border. */
const AROUND = scale(Spacing.three) * 4 + 2;

/** Three across on a phone, however narrow; more at full size where there's room. */
const tileWidth = (screen: number) => Math.min(TILE_WIDTH, Math.floor((screen - AROUND - GAP * 2) / 3));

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
  onShown,
}: {
  /** Receives the picture now showing (null while none is). */
  onShown?: (src: string | null) => void;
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
    onShown?.(shown && shown === src ? shown : null);
  }, [onShown, shown, src]);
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
          // Stand-ins are told apart by size, so those services' pictures are decoded at full size.
          allowDownscaling={!needsFullSizeDecode(src)}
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
  const width = tileWidth(useWindowDimensions().width);
  const reconnects = useReconnects();
  const offline = useOffline();
  // What each cover is doing, for the fix sheet's details.
  const status = useRef(new Map<string, string[]>());
  // The picture each cover is showing, for the larger view on a long press.
  const showing = useRef(new Map<string, string | null>());
  const [viewing, setViewing] = useState<{ volume: GridVolume; src: string } | null>(null);

  return (
    <View style={styles.grid}>
      {volumes.map((v) => {
        // A volume you own inside an omnibus is shown greyed: on your shelf, but not as itself.
        const tone = v.viaOmnibus
          ? theme.textSecondary
          : v.state === 'owned'
            ? theme.owned
            : v.state === 'missing' || v.state === 'missing-gap'
              ? theme.missing
              : theme.textSecondary;
        const extra = v.preordered ? 'Preordered' : v.wishlist ? 'Wishlist' : null;
        const label =
          (v.state === 'upcoming' || v.state === 'unknown') && v.dateLabel
            ? v.dateLabel
            : v.viaOmnibus
              ? v.omnibusLabel === 'Special edition'
                ? 'Special edition'
                : `In ${v.omnibusLabel ?? 'omnibus'}`
              : v.partial
                ? `Part in ${v.partial.owned.join(', ')}`
                : STATE_LABEL[v.state];
        return (
          <View key={v.id} style={{ width }}>
            <Pressable
              accessibilityRole="checkbox"
              accessibilityState={{
                checked: v.state === 'upcoming' ? v.preordered : v.state === 'owned',
              }}
              accessibilityLabel={`${isCollected(v.edition) ? `${editionLabel(v.edition)} ${v.number}` : `Volume ${v.number}`}, ${v.viaOmnibus ? `Owned in ${v.omnibusLabel ?? 'omnibus'}` : v.partial ? `Partly owned: you have ${v.partial.owned.join(', ')}, not ${v.partial.missing.join(', ')}` : STATE_LABEL[v.state]}${v.dateLabel ? ` ${v.dateLabel}` : ''}${v.preordered ? ', preordered' : ''}`}
              accessibilityHint={
                v.state === 'upcoming'
                  ? 'Toggles preordered'
                  : v.state === 'owned'
                    ? 'Removes it from your collection'
                    : 'Adds it to your collection'
              }
              onPress={() => onPressCover(v)}
              // Long press: the cover larger (with a way to fix it), or the fix sheet when there's none.
              onLongPress={() => {
                const src = showing.current.get(v.id);
                if (src) setViewing({ volume: v, src });
                else onFixCover?.(v, status.current.get(v.id) ?? []);
              }}
              style={({ pressed, hovered }: { pressed: boolean; hovered?: boolean }) => ({
                opacity: pressed ? 0.7 : 1,
                transform: [{ scale: hovered ? 1.03 : 1 }],
              })}
            >
              <View
                style={[
                  styles.frame,
                  {
                    borderColor: v.state === 'owned' && !v.viaOmnibus ? 'transparent' : tone,
                    borderWidth: v.state === 'owned' && !v.viaOmnibus ? 0 : 1.5,
                    borderStyle: v.state === 'upcoming' || v.state === 'unknown' ? 'dashed' : 'solid',
                    margin: v.state === 'owned' && !v.viaOmnibus ? 3 : 1.5,
                  },
                ]}
              >
                <VolumeCover
                  // A new list of pictures (after a refresh), or the signal coming back, starts over
                  // from the first one.
                  key={`${reconnects}|${v.covers.join('|')}`}
                  sources={v.covers}
                  number={v.number}
                  kind={v.coverKind ?? (isCollected(v.edition) ? (editionLabel(v.edition) ?? 'Edition') : 'Vol.')}
                  color={theme.backgroundSelected}
                  dim={v.state !== 'owned' || Boolean(v.viaOmnibus)}
                  // Without signal the reason is plain, and there's nothing to fix.
                  onWhy={onFixCover && !offline ? (reasons) => onFixCover(v, reasons) : undefined}
                  onStatus={(lines) => status.current.set(v.id, lines)}
                  onShown={(src) => showing.current.set(v.id, src)}
                />
                {/* Owned check, top left */}
                {v.state === 'owned' ? (
                  <View
                    style={[
                      styles.check,
                      styles.topLeft,
                      { backgroundColor: v.viaOmnibus ? 'rgba(120,120,135,0.9)' : theme.owned },
                    ]}
                  >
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
                accessibilityLabel={`${isCollected(v.edition) ? `${editionLabel(v.edition)} ${v.number}` : `Volume ${v.number}`} read`}
                onPress={() => onToggleRead(v)}
                style={({ pressed }) => [
                  styles.readButton,
                  {
                    backgroundColor: v.read
                      ? theme.accent
                      : v.readViaOmnibus || v.readViaVolumes
                        ? theme.backgroundSelected
                        : 'transparent',
                    borderColor: v.read ? theme.accent : theme.border,
                    opacity: pressed ? 0.7 : 1,
                  },
                ]}
              >
                <T
                  size={11}
                  weight="600"
                  color={v.read ? theme.accentText : theme.textSecondary}
                  style={{ textAlign: 'center' }}
                >
                  {v.read
                    ? '✓ Read'
                    : v.readViaOmnibus
                      ? '✓ Read in omnibus'
                      : v.readViaVolumes
                        ? `✓ Read as ${v.readViaVolumes}`
                        : 'Mark read'}
                </T>
              </Pressable>
            ) : null}
          </View>
        );
      })}
      <CoverViewer
        viewing={viewing}
        onClose={() => setViewing(null)}
        onFix={
          onFixCover && viewing
            ? () => {
                const v = viewing.volume;
                setViewing(null);
                onFixCover(v, status.current.get(v.id) ?? []);
              }
            : undefined
        }
      />
    </View>
  );
}

/**
 * A volume's cover shown large over the page. The picture keeps its own shape ("contain"),
 * so it's never stretched or cropped, whatever its size.
 */
function CoverViewer({
  viewing,
  onClose,
  onFix,
}: {
  viewing: { volume: GridVolume; src: string } | null;
  onClose: () => void;
  onFix?: () => void;
}) {
  const { width, height } = useWindowDimensions();
  const boxWidth = Math.min(width * 0.86, scale(440));
  const about = viewing?.volume.description;
  const boxHeight = Math.min(height * (about ? 0.48 : 0.68), boxWidth * 1.5);
  return (
    <Modal visible={Boolean(viewing)} transparent animationType="fade" onRequestClose={onClose}>
      <Pressable
        onPress={onClose}
        accessibilityLabel="Close"
        style={{
          flex: 1,
          backgroundColor: 'rgba(5,5,8,0.97)',
          alignItems: 'center',
          justifyContent: 'center',
          gap: scale(Spacing.three),
        }}
      >
        {viewing ? (
          <>
            <Image
              source={coverSource(viewing.src)}
              style={{ width: boxWidth, height: boxHeight }}
              contentFit="contain"
              transition={150}
              accessibilityLabel={`${viewing.volume.label} cover`}
            />
            <T display size={28} color="#fff">
              {viewing.volume.label}
            </T>
            {about ? (
              <ScrollView style={{ width: boxWidth, maxHeight: height * 0.24, flexGrow: 0 }}>
                {/* Taps on the text don't close the page, so it can be scrolled. */}
                <Pressable accessible={false}>
                  <T size={14} color="#ddd">
                    {about}
                  </T>
                </Pressable>
              </ScrollView>
            ) : null}
            <View style={{ flexDirection: 'row', gap: scale(Spacing.two) }}>
              {onFix ? <Button small kind="secondary" label="Report this cover" onPress={onFix} /> : null}
              <Button small label="Close" onPress={onClose} />
            </View>
          </>
        ) : null}
      </Pressable>
    </Modal>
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
      {item('Missing', theme.missing)}
      {item('Upcoming', theme.textSecondary, true)}
      {item('In an omnibus you own', 'rgba(120,120,135,0.9)')}
    </View>
  );
}

const styles = StyleSheet.create({
  grid: { flexDirection: 'row', flexWrap: 'wrap', columnGap: GAP, rowGap: scale(Spacing.three) },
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
    paddingHorizontal: 4,
    alignItems: 'center',
  },
});
