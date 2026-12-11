import { Image } from "expo-image";
import { Link } from "expo-router";
import { Pressable, StyleSheet, View } from "react-native";

import { T } from "@/components/ui";
import { useTheme } from "@/hooks/use-theme";
import { seriesTotals, todayIso, totalsLine } from "@/lib/collection";
import { userVolume, type LibraryEntry } from "@/lib/data";

export function toVolumeInputs(entry: Pick<LibraryEntry, "volumes">) {
  return entry.volumes.map((v) => ({
    number: v.number,
    edition: v.edition,
    releaseDate: v.release_date,
    ...userVolume(v),
  }));
}

export function SeriesCard({
  entry,
  width,
}: {
  entry: LibraryEntry;
  width: number;
}) {
  const theme = useTheme();
  const totals = seriesTotals(toVolumeInputs(entry), todayIso());
  const chapter =
    entry.current_chapter !== null
      ? `Ch. ${entry.current_chapter}`
      : "Not started";

  return (
    <View style={{ width }}>
      <Link
        href={{ pathname: "/series/[id]", params: { id: entry.series_id } }}
        asChild
      >
        <Pressable style={({ pressed }) => ({ opacity: pressed ? 0.8 : 1 })}>
          <View
            style={[
              styles.coverWrap,
              {
                backgroundColor:
                  entry.series.cover_color ?? theme.backgroundElement,
              },
            ]}
          >
            {entry.series.cover_url ? (
              <Image
                source={entry.series.cover_url}
                style={StyleSheet.absoluteFill}
                contentFit="cover"
                transition={150}
              />
            ) : (
              <T size={13} secondary style={{ padding: 8 }}>
                {entry.series.title_display}
              </T>
            )}
            {totals.missingCount > 0 && entry.collects_physical ? (
              <View
                style={[
                  styles.badge,
                  {
                    backgroundColor: totals.gapCount
                      ? theme.gap
                      : theme.missing,
                  },
                ]}
              >
                <T size={12} weight="700" color="#fff">
                  {totals.missingCount} missing
                </T>
              </View>
            ) : null}
          </View>
          <T size={14} weight="600" numberOfLines={2} style={{ marginTop: 6 }}>
            {entry.series.title_display}
          </T>
          <T size={12} secondary numberOfLines={1}>
            {chapter}
            {entry.read_source ? ` · ${entry.read_source}` : ""}
          </T>
          {entry.collects_physical ? (
            <T size={12} secondary numberOfLines={2}>
              {totalsLine(totals)}
            </T>
          ) : null}
        </Pressable>
      </Link>
    </View>
  );
}

const styles = StyleSheet.create({
  coverWrap: {
    aspectRatio: 2 / 3,
    borderRadius: 8,
    overflow: "hidden",
    justifyContent: "flex-end",
  },
  badge: {
    position: "absolute",
    top: 6,
    right: 6,
    borderRadius: 999,
    paddingHorizontal: 8,
    paddingVertical: 2,
  },
});
