import React, { type ReactNode } from 'react';
import { type SukoonPresetName } from './presets';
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
export declare function SukoonProvider({ preset, colorScheme, fontFamily, overlayHosts, children, }: SukoonProviderProps): React.JSX.Element;
