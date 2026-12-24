import React from 'react';
import { type ViewStyle } from 'react-native';
export interface SeedDotProps {
    size?: number;
    color?: string;
    /** Gentle breathing pulse (Seed Bloom heartbeat). */
    pulse?: boolean;
    style?: ViewStyle;
}
/** The golden seed dot — Sukoon's signature mark. */
export declare function SeedDot({ size, color, pulse, style }: SeedDotProps): React.JSX.Element;
