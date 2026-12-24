import React, { type ReactNode } from 'react';
import { type ViewStyle } from 'react-native';
export interface BottomNavItem {
    key: string;
    label: string;
    /** Icon node, or a render function receiving the active state. */
    icon: ReactNode | ((active: boolean) => ReactNode);
    badge?: number | string;
}
export interface BottomNavProps {
    items: BottomNavItem[];
    activeKey: string;
    onChange: (key: string) => void;
    /** Float above content (absolute, bottom inset). Default true. */
    floating?: boolean;
    style?: ViewStyle;
    testID?: string;
}
/**
 * Floating pill bottom navigation. The active tab blooms into a tonal pill
 * with the golden seed dot; the indicator travels with Seed Bloom motion.
 */
export declare function BottomNav({ items, activeKey, onChange, floating, style, testID, }: BottomNavProps): React.JSX.Element;
