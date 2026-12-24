import React from 'react';
import { type IslandOptions } from '../theme/context';
export type { IslandOptions } from '../theme/context';
export { useIsland } from '../theme/context';
export interface IslandHandle {
    show: (options: IslandOptions) => void;
    hide: () => void;
    expand: () => void;
    collapse: () => void;
}
/**
 * Overlay host rendered automatically by SukoonProvider — you normally don't
 * render this yourself; call `useIsland().show({...})` from anywhere.
 */
export declare function SukoonIslandHost(): React.JSX.Element | null;
export interface IslandProps {
    /** Declarative visibility. Omit to drive purely via ref. */
    visible?: boolean;
    options?: IslandOptions;
    onDismiss?: () => void;
    /** Distance from the top of the screen. Default 12. */
    top?: number;
}
/**
 * Standalone Sukoon Island pill with an imperative ref API:
 *
 * ```tsx
 * const island = useRef<IslandHandle>(null);
 * <Island ref={island} />
 * island.current?.show({ title: 'تم الحفظ', message: '...' });
 * ```
 *
 * For app-wide use prefer `useIsland()` — SukoonProvider hosts the island.
 */
export declare const Island: React.ForwardRefExoticComponent<IslandProps & React.RefAttributes<IslandHandle>>;
