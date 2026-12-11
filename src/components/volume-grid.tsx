import { Image } from "expo-image";
import { useState } from "react";
import { Pressable, StyleSheet, View } from "react-native";

import { T } from "@/components/ui";
import { Spacing } from "@/constants/theme";
import { useTheme } from "@/hooks/use-theme";
import type { VolumeState } from "@/lib/collection";

export type GridVolume = {
  id: string;
  number: number;
  edition: string;
  state: VolumeState;
  read: boolean;
  wishlist: boolean;
  preordered: boolean;
  chaptersRead: boolean;
  /** Cover images to try, best first. */
  covers: string[];
  /** Release date shown on upcoming volumes, e.g. "Mar 3, 2027". */
  dateLabel?: string | null;
};

const STATE_LABEL: Record<VolumeState, string> = {
  owned: "Owned",
  "missing-gap": "Missing",
  missing: "Missing",
  upcoming: "Upcoming",
};

const TILE_WIDTH = 96;

/** Tries each cover source in turn and falls back to a plain numbered card. */
function VolumeCover({
  sources,
  number,
  color,
  dim,
}: {
  sources: string[];
  number: number;
  color: string;
  dim: boolean;
}) {
  const theme = useTheme();
  const [index, setIndex] = useState(0);
  const src = sources[index];
  return (
    <View style={[styles.cover, { backgroundColor: color }]}>
      {src ? (
        <Image
          key={src}
          source={src}
          style={[StyleSheet.absoluteFill, { opacity: dim ? 0.38 : 1 }]}
          contentFit="cover"
          transition={120}
          recyclingKey={src}
          onError={() => setIndex((i) => i + 1)}
        />
      ) : (
        <View
          style={[
            StyleSheet.absoluteFill,
            styles.placeholder,
            { opacity: dim ? 0.6 : 1 },
          ]}
        >
          <T size={12} weight="600" color={theme.textSecondary}>
            Vol.
          </T>
          <T size={30} weight="700" color={theme.textSecondary}>
            {number}
          </T>
        </View>
      )}
    </View>
  );
}

export function VolumeGrid({
  volumes,
  onPressCover,
  onToggleRead,
}: {
  volumes: GridVolume[];
  onPressCover: (v: GridVolume) => void;
  onToggleRead: (v: GridVolume) => void;
}) {
  const theme = useTheme();

  return (
    <View style={styles.grid}>
      {volumes.map((v) => {
        const tone =
          v.state === "owned"
            ? theme.owned
            : v.state === "missing-gap"
              ? theme.gap
              : v.state === "missing"
                ? theme.missing
                : theme.textSecondary;
        const extra = v.preordered
          ? "Preordered"
          : v.wishlist
            ? "Wishlist"
            : null;
        const label =
          v.state === "upcoming" && v.dateLabel
            ? v.dateLabel
            : STATE_LABEL[v.state];
        return (
          <View key={v.id} style={styles.tile}>
            <Pressable
              accessibilityRole="checkbox"
              accessibilityState={{
                checked:
                  v.state === "upcoming" ? v.preordered : v.state === "owned",
              }}
              accessibilityLabel={`Volume ${v.number}, ${STATE_LABEL[v.state]}${v.dateLabel ? ` ${v.dateLabel}` : ""}${v.preordered ? ", preordered" : ""}`}
              accessibilityHint={
                v.state === "upcoming"
                  ? "Toggles preordered"
                  : v.state === "owned"
                    ? "Removes it from your collection"
                    : "Adds it to your collection"
              }
              onPress={() => onPressCover(v)}
              style={({
                pressed,
                hovered,
              }: {
                pressed: boolean;
                hovered?: boolean;
              }) => ({
                opacity: pressed ? 0.7 : 1,
                transform: [{ scale: hovered ? 1.03 : 1 }],
              })}
            >
              <View
                style={[
                  styles.frame,
                  {
                    borderColor: v.state === "owned" ? "transparent" : tone,
                    borderWidth:
                      v.state === "missing-gap"
                        ? 2.5
                        : v.state === "owned"
                          ? 0
                          : 1.5,
                    borderStyle: v.state === "upcoming" ? "dashed" : "solid",
                    margin:
                      v.state === "missing-gap"
                        ? 0.5
                        : v.state === "owned"
                          ? 3
                          : 1.5,
                  },
                ]}
              >
                <VolumeCover
                  sources={v.covers}
                  number={v.number}
                  color={theme.backgroundSelected}
                  dim={v.state !== "owned"}
                />
                {/* Owned check, top left */}
                {v.state === "owned" ? (
                  <View
                    style={[
                      styles.check,
                      styles.topLeft,
                      { backgroundColor: theme.owned },
                    ]}
                  >
                    <T size={12} weight="700" color="#fff">
                      ✓
                    </T>
                  </View>
                ) : null}
                {extra ? (
                  <View
                    style={[
                      styles.badge,
                      styles.bottomLeft,
                      { backgroundColor: "rgba(0,0,0,0.65)" },
                    ]}
                  >
                    <T size={10} weight="600" color="#fff">
                      {extra}
                    </T>
                  </View>
                ) : null}
              </View>
              <T size={13} weight="700" style={{ marginTop: 4 }}>
                {v.edition === "standard"
                  ? `Vol. ${v.number}`
                  : `${v.edition} ${v.number}`}
              </T>
              <T size={11} weight="600" color={tone} numberOfLines={1}>
                {label}
              </T>
            </Pressable>
            {v.state !== "upcoming" ? (
              <Pressable
                accessibilityRole="checkbox"
                accessibilityState={{ checked: v.read }}
                accessibilityLabel={`Volume ${v.number} read`}
                onPress={() => onToggleRead(v)}
                style={({ pressed }) => [
                  styles.readButton,
                  {
                    backgroundColor: v.read ? theme.accent : "transparent",
                    borderColor: v.read ? theme.accent : theme.border,
                    opacity: pressed ? 0.7 : 1,
                  },
                ]}
              >
                <T
                  size={11}
                  weight="600"
                  color={
                    v.read
                      ? theme.accentText
                      : v.chaptersRead
                        ? theme.text
                        : theme.textSecondary
                  }
                >
                  {v.read
                    ? "✓ Read"
                    : v.chaptersRead
                      ? "Read online"
                      : "Mark read"}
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
    <View style={{ flexDirection: "row", alignItems: "center", gap: 4 }}>
      <View
        style={{
          width: 12,
          height: 16,
          borderRadius: 2,
          borderColor: color,
          borderWidth: 1.5,
          borderStyle: dashed ? "dashed" : "solid",
          backgroundColor: theme.backgroundSelected,
        }}
      />
      <T size={12} secondary>
        {label}
      </T>
    </View>
  );
  return (
    <View
      style={{ flexDirection: "row", flexWrap: "wrap", gap: Spacing.three }}
    >
      {item("Owned", theme.owned)}
      {item("Missing, gap in shelf", theme.gap)}
      {item("Missing", theme.missing)}
      {item("Upcoming", theme.textSecondary, true)}
    </View>
  );
}

const styles = StyleSheet.create({
  grid: { flexDirection: "row", flexWrap: "wrap", gap: Spacing.three },
  tile: { width: TILE_WIDTH },
  frame: { borderRadius: 8, overflow: "hidden", alignSelf: "stretch" },
  cover: { aspectRatio: 2 / 3, width: "100%" },
  placeholder: { alignItems: "center", justifyContent: "center" },
  badge: {
    position: "absolute",
    borderRadius: 999,
    paddingHorizontal: 6,
    paddingVertical: 1,
  },
  topLeft: { top: 4, left: 4 },
  check: {
    position: "absolute",
    width: 20,
    height: 20,
    borderRadius: 10,
    alignItems: "center",
    justifyContent: "center",
  },
  topRight: { top: 4, right: 4 },
  bottomLeft: { bottom: 4, left: 4 },
  readButton: {
    marginTop: 4,
    borderWidth: 1,
    borderRadius: 999,
    paddingVertical: 2,
    alignItems: "center",
  },
});
