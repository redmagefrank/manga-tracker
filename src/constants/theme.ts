/**
 * Below are the colors that are used in the app. The colors are defined in the light and dark mode.
 * There are many other ways to style your app. For example, [Nativewind](https://www.nativewind.dev/), [Tamagui](https://tamagui.dev/), [unistyles](https://unistyl.es/), etc.
 */

import '@/global.css';

import { Platform } from 'react-native';

// "Night Market": a dark-first look. Light mode isn't offered yet, so both schemes share it.
const NightMarket = {
  text: '#F4F4F8',
  background: '#0D0D12',
  backgroundElement: '#17171F',
  backgroundSelected: '#23232E',
  textSecondary: '#9B9BAB',
  accent: '#FF4D8D',
  accentText: '#FFFFFF',
  owned: '#22C55E',
  ownedSoft: '#0F2A1A',
  missing: '#F43F5E',
  missingSoft: '#3A1320',
  gap: '#E11D48',
  gapSoft: '#3A1320',
  border: '#2A2A36',
  /** Shelf states, also used by the stats and milestones. */
  complete: '#22C55E',
  caughtUp: '#38BDF8',
  hiatus: '#A78BFA',
  reading: '#FF8A1F',
  gold: '#FACC15',
} as const;

export const Colors = { light: NightMarket, dark: NightMarket } as const;

export type ThemeColor = keyof typeof Colors.light & keyof typeof Colors.dark;

export const Fonts = Platform.select({
  ios: {
    /** iOS `UIFontDescriptorSystemDesignDefault` */
    sans: 'system-ui',
    /** iOS `UIFontDescriptorSystemDesignSerif` */
    serif: 'ui-serif',
    /** iOS `UIFontDescriptorSystemDesignRounded` */
    rounded: 'ui-rounded',
    /** iOS `UIFontDescriptorSystemDesignMonospaced` */
    mono: 'ui-monospace',
  },
  default: {
    sans: 'normal',
    serif: 'serif',
    rounded: 'normal',
    mono: 'monospace',
  },
  web: {
    sans: 'var(--font-display)',
    serif: 'var(--font-serif)',
    rounded: 'var(--font-rounded)',
    mono: 'var(--font-mono)',
  },
});

/** Font families loaded in the root layout (Bebas Neue for headings, Space Grotesk for text). */
export const Family = {
  display: 'BebasNeue_400Regular',
  regular: 'SpaceGrotesk_400Regular',
  medium: 'SpaceGrotesk_500Medium',
  semibold: 'SpaceGrotesk_600SemiBold',
  bold: 'SpaceGrotesk_700Bold',
} as const;

export const Spacing = {
  half: 2,
  one: 4,
  two: 8,
  three: 16,
  four: 24,
  five: 32,
  six: 64,
} as const;

export const BottomTabInset = Platform.select({ ios: 50, android: 80 }) ?? 0;
/** Everything is drawn larger on the web, where the app is used on a desktop screen. */
export const WebScale = Platform.OS === 'web' ? 1.25 : 1;
/** Scales a size for the current platform. */
export const scale = (n: number) => Math.round(n * WebScale);

export const MaxContentWidth = Platform.OS === 'web' ? 1120 : 800;
