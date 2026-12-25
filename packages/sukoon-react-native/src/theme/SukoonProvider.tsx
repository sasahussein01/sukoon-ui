import React, { useCallback, useMemo, useRef, useState, type ReactNode } from 'react';
import { I18nManager, useColorScheme } from 'react-native';
import { SukoonIslandHost } from '../components/Island';
import { SukoonToastHost } from '../components/Toast';
import {
  SukoonContext,
  type IslandOptions,
  type IslandState,
  type SukoonContextValue,
  type SukoonTheme,
  type ToastOptions,
  type ToastState,
} from './context';
import { sukoonPresets, type SukoonPresetName } from './presets';
import {
  sukoonGlass,
  sukoonIsland,
  sukoonMotion,
  sukoonRadius,
  sukoonSpacing,
  sukoonTypography,
} from './tokens';

export interface SukoonProviderProps {
  /** One of the 10 presets. Default 'sukoon' (flagship). */
  preset?: SukoonPresetName;
  /** 'light' | 'dark' | 'system' (follows the OS). Default 'system'. */
  colorScheme?: 'light' | 'dark' | 'system';
  /**
   * Custom font family for all Sukoon text (e.g. 'IBMPlexSansArabic' loaded
   * via expo-font). Default: platform font with native Arabic shaping.
   */
  fontFamily?: string;
  /** Set false if you render your own Island/Toast hosts. Default true. */
  overlayHosts?: boolean;
  children: ReactNode;
}

/**
 * Root provider: theme + Island/Toast overlay hosts.
 *
 * ```tsx
 * <SukoonProvider preset="sukoon" colorScheme="system">
 *   <App />
 * </SukoonProvider>
 * ```
 */
export function SukoonProvider({
  preset = 'sukoon',
  colorScheme = 'system',
  fontFamily,
  overlayHosts = true,
  children,
}: SukoonProviderProps) {
  const systemScheme = useColorScheme();
  const scheme =
    colorScheme === 'system' ? (systemScheme === 'dark' ? 'dark' : 'light') : colorScheme;

  const [island, setIsland] = useState<IslandState | null>(null);
  const [toast, setToast] = useState<ToastState | null>(null);
  const idRef = useRef(0);

  const showIsland = useCallback((options: IslandOptions) => {
    const id = ++idRef.current;
    setIsland({ ...options, id });
    return id;
  }, []);
  const hideIsland = useCallback(() => setIsland(null), []);
  const showToast = useCallback((options: ToastOptions) => {
    const id = ++idRef.current;
    setToast({ ...options, id });
    return id;
  }, []);
  const hideToast = useCallback(() => setToast(null), []);

  const value = useMemo<SukoonContextValue>(() => {
    const presetObj = sukoonPresets[preset];
    const theme: SukoonTheme = {
      presetName: preset,
      preset: presetObj,
      scheme,
      isDark: scheme === 'dark',
      colors: presetObj[scheme],
      isRTL: I18nManager.isRTL,
      fontFamily,
      spacing: sukoonSpacing,
      radius: sukoonRadius,
      typography: sukoonTypography,
      motion: sukoonMotion,
      glass: sukoonGlass,
      island: sukoonIsland,
    };
    return { theme, island, toast, showIsland, hideIsland, showToast, hideToast };
  }, [preset, scheme, fontFamily, island, toast, showIsland, hideIsland, showToast, hideToast]);

  return (
    <SukoonContext.Provider value={value}>
      {children}
      {overlayHosts ? (
        <>
          <SukoonIslandHost />
          <SukoonToastHost />
        </>
      ) : null}
    </SukoonContext.Provider>
  );
}
