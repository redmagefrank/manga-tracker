// A series' picture: tries each source in turn, skipping any that fails to load or is a
// "Cover Coming Soon" stand-in, and shows nothing (or the fallback) when none works.

import { Image } from 'expo-image';
import { useState, type ReactNode } from 'react';
import { StyleSheet } from 'react-native';

import { useReconnects } from '@/lib/connection';
import { coverSource, isPlaceholderCover, needsFullSizeDecode } from '@/lib/covers';

type Props = { sources: string[]; fallback?: ReactNode };

/** Starts over from the first source whenever the list changes, or the signal comes back. */
export function SeriesCover(props: Props) {
  const reconnects = useReconnects();
  return <Pictures key={`${reconnects}|${props.sources.join('|')}`} {...props} />;
}

function Pictures({ sources, fallback = null }: Props) {
  const [index, setIndex] = useState(0);
  const [shown, setShown] = useState(false);
  const src = sources[index];
  if (!src) return <>{fallback}</>;
  const next = () => {
    setShown(false);
    setIndex((i) => i + 1);
  };
  return (
    <>
      {shown ? null : fallback}
      <Image
        key={src}
        source={coverSource(src)}
        allowDownscaling={!needsFullSizeDecode(src)}
        recyclingKey={src}
        style={[StyleSheet.absoluteFill, { opacity: shown ? 1 : 0 }]}
        contentFit="cover"
        transition={150}
        onError={next}
        onLoad={(e) => (isPlaceholderCover(src, e.source.width, e.source.height) ? next() : setShown(true))}
      />
    </>
  );
}
