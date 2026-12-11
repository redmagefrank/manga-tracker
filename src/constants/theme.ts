/**
 * Below are the colors that are used in the app. The colors are defined in the light and dark mode.
 * There are many other ways to style your app. For example, [Nativewind](https://www.nativewind.dev/), [Tamagui](https://tamagui.dev/), [unistyles](https://unistyl.es/), etc.
 */

import '@/global.css';

import { Platform } from 'react-native';

export const Colors = {
  light: {
    text: '#000000',
    background: '#ffffff',
    backgroundElement: '#F0F0F3',
    backgroundSelected: '#E0E1E6',
    textSecondary: '#60646C',
    accent: '#2563EB',
    accentText: '#ffffff',
    owned: '#15803D',
    ownedSoft: '#DCFCE7',
    missing: '#B45309',
    missingSoft: '#FEF3C7',
    gap: '#B91C1C',
    gapSoft: '#FEE2E2',
    border: '#D9D9E0',
  },
  dark: {
    text: '#ffffff',
    background: '#000000',
    backgroundElement: '#212225',
    backgroundSelected: '#2E3135',
    textSecondary: '#B0B4BA',
    accent: '#60A5FA',
    accentText: '#000000',
    owned: '#4ADE80',
    ownedSoft: '#14532D',
    missing: '#FBBF24',
    missingSoft: '#451A03',
    gap: '#F87171',
    gapSoft: '#450A0A',
    border: '#3A3D42',
  },
} as const;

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
