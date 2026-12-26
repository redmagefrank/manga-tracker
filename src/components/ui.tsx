import type { ReactNode } from 'react';
import {
  ActivityIndicator,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  TextInput,
  View,
  type StyleProp,
  type TextInputProps,
  type ViewStyle,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { Family, MaxContentWidth, scale, Spacing } from '@/constants/theme';
import { useTheme } from '@/hooks/use-theme';

export function Screen({
  children,
  scroll = true,
  padded = true,
}: {
  children: ReactNode;
  scroll?: boolean;
  /** False for a page that is one long list, which sets its own width and padding. */
  padded?: boolean;
}) {
  const theme = useTheme();
  const inner = padded ? <View style={styles.inner}>{children}</View> : children;
  return (
    <SafeAreaView edges={['bottom', 'left', 'right']} style={{ flex: 1, backgroundColor: theme.background }}>
      {scroll ? (
        <ScrollView contentContainerStyle={styles.scroll} keyboardShouldPersistTaps="handled">
          {inner}
        </ScrollView>
      ) : (
        inner
      )}
    </SafeAreaView>
  );
}

export function T({
  children,
  size = 16,
  weight = '500',
  secondary,
  color,
  style,
  numberOfLines,
  display,
}: {
  children: ReactNode;
  size?: number;
  weight?: '400' | '500' | '600' | '700';
  /** The tall heading face (Bebas Neue), in capitals. */
  display?: boolean;
  secondary?: boolean;
  color?: string;
  style?: StyleProp<any>;
  numberOfLines?: number;
}) {
  const theme = useTheme();
  return (
    <Text
      numberOfLines={numberOfLines}
      style={[
        {
          fontSize: scale(size),
          lineHeight: Math.round(scale(size) * (display ? 1.1 : 1.4)),
          fontFamily: display ? Family.display : FAMILY_BY_WEIGHT[weight],
          color: color ?? (secondary ? theme.textSecondary : theme.text),
        },
        style,
      ]}
    >
      {children}
    </Text>
  );
}

/** A card's heading: small capitals, spaced out ("COLLECTION COMPLETION"). */
export function Label({ children, color, style }: { children: ReactNode; color?: string; style?: StyleProp<any> }) {
  const theme = useTheme();
  return (
    <Text
      style={[
        {
          fontFamily: Family.semibold,
          fontSize: scale(12),
          letterSpacing: scale(1.6),
          textTransform: 'uppercase',
          color: color ?? theme.textSecondary,
        },
        style,
      ]}
    >
      {children}
    </Text>
  );
}

const FAMILY_BY_WEIGHT = {
  '400': Family.regular,
  '500': Family.medium,
  '600': Family.semibold,
  '700': Family.bold,
} as const;

export function Button({
  label,
  onPress,
  kind = 'primary',
  disabled,
  busy,
  small,
}: {
  label: string;
  onPress: () => void;
  kind?: 'primary' | 'secondary' | 'danger';
  disabled?: boolean;
  busy?: boolean;
  small?: boolean;
}) {
  const theme = useTheme();
  const bg = kind === 'primary' ? theme.accent : kind === 'danger' ? theme.gapSoft : theme.backgroundElement;
  const fg = kind === 'primary' ? theme.accentText : kind === 'danger' ? theme.gap : theme.text;
  return (
    <Pressable
      accessibilityRole="button"
      onPress={onPress}
      disabled={disabled || busy}
      style={({ pressed }) => [
        styles.button,
        small && styles.buttonSmall,
        { backgroundColor: bg, opacity: disabled ? 0.5 : pressed ? 0.75 : 1 },
        kind === 'secondary' && {
          borderWidth: 1,
          borderColor: theme.border,
          backgroundColor: theme.backgroundSelected,
        },
      ]}
    >
      {busy ? (
        <ActivityIndicator color={fg} />
      ) : (
        <T size={small ? 14 : 16} weight="600" color={fg}>
          {label}
        </T>
      )}
    </Pressable>
  );
}

export function Chip({
  label,
  selected,
  onPress,
  tone,
}: {
  label: string;
  selected?: boolean;
  onPress?: () => void;
  tone?: 'owned' | 'missing' | 'gap';
}) {
  const theme = useTheme();
  const toneColor = tone ? theme[tone] : theme.accent;
  return (
    <Pressable
      accessibilityRole={onPress ? 'button' : undefined}
      accessibilityState={{ selected }}
      onPress={onPress}
      style={[
        styles.chip,
        {
          borderColor: selected ? toneColor : theme.border,
          backgroundColor: selected ? theme.backgroundSelected : 'transparent',
        },
      ]}
    >
      <T size={13} weight={selected ? '600' : '500'} color={selected ? toneColor : theme.textSecondary}>
        {label}
      </T>
    </Pressable>
  );
}

export function Field(props: TextInputProps & { label?: string }) {
  const theme = useTheme();
  const { label, style, ...rest } = props;
  return (
    <View style={{ gap: Spacing.one }}>
      {label ? (
        <T size={13} secondary>
          {label}
        </T>
      ) : null}
      <TextInput
        placeholderTextColor={theme.textSecondary}
        {...rest}
        style={[
          styles.field,
          { color: theme.text, borderColor: theme.border, backgroundColor: theme.backgroundElement },
          style,
        ]}
      />
    </View>
  );
}

export function Card({ children, style }: { children: ReactNode; style?: StyleProp<ViewStyle> }) {
  const theme = useTheme();
  return <View style={[styles.card, { backgroundColor: theme.backgroundElement }, style]}>{children}</View>;
}

/** A progress bar: `pct` from 0 to 100. */
export function Bar({ pct, color, height = 10 }: { pct: number; color: string; height?: number }) {
  const theme = useTheme();
  return (
    <View
      style={{
        height: scale(height),
        borderRadius: scale(height) / 2,
        overflow: 'hidden',
        backgroundColor: theme.backgroundSelected,
      }}
    >
      <View style={{ width: `${Math.min(100, Math.max(0, pct))}%`, height: '100%', backgroundColor: color }} />
    </View>
  );
}

/** A small rounded tag, like "2 missing" on a cover. `dark` is for light colors such as gold. */
export function Pill({ label, color, dark }: { label: string; color: string; dark?: boolean }) {
  return (
    <View style={[styles.pill, { backgroundColor: color }]}>
      <T size={12} weight="700" color={dark ? '#17171F' : '#fff'}>
        {label}
      </T>
    </View>
  );
}

/** The card at the top of a list: its big number and what it counts. */
export function CountCard({
  label,
  count,
  detail,
  color,
  children,
}: {
  label: string;
  count: number;
  detail: string;
  color: string;
  children?: ReactNode;
}) {
  return (
    <Card>
      <Label>{label}</Label>
      <View style={{ flexDirection: 'row', alignItems: 'baseline', gap: Spacing.two }}>
        <T display size={72} color={color}>
          {count.toLocaleString()}
        </T>
        <T size={14} secondary style={{ flexShrink: 1 }}>
          {detail}
        </T>
      </View>
      {children}
    </Card>
  );
}

export function ErrorText({ error }: { error: string | null }) {
  const theme = useTheme();
  if (!error) return null;
  return (
    <T size={14} color={theme.gap}>
      {error}
    </T>
  );
}

const styles = StyleSheet.create({
  scroll: { flexGrow: 1 },
  inner: {
    width: '100%',
    maxWidth: MaxContentWidth,
    alignSelf: 'center',
    padding: scale(Spacing.three),
    gap: scale(Spacing.three),
    flexGrow: 1,
  },
  button: {
    paddingVertical: scale(12),
    paddingHorizontal: scale(Spacing.three),
    borderRadius: scale(10),
    alignItems: 'center',
    justifyContent: 'center',
    minHeight: scale(44),
  },
  buttonSmall: { paddingVertical: scale(6), minHeight: scale(34), paddingHorizontal: scale(12) },
  pill: { borderRadius: 999, paddingHorizontal: scale(8), paddingVertical: scale(2), alignSelf: 'flex-start' },
  chip: { borderWidth: 1, borderRadius: 999, paddingVertical: scale(4), paddingHorizontal: scale(12) },
  field: {
    borderWidth: 1,
    borderRadius: scale(10),
    paddingHorizontal: scale(12),
    paddingVertical: scale(10),
    fontSize: scale(16),
    fontFamily: Family.regular,
  },
  card: {
    borderRadius: scale(16),
    padding: scale(Spacing.three),
    gap: scale(Spacing.two),
    borderWidth: 1,
    borderColor: 'rgba(255,255,255,0.06)',
  },
});
