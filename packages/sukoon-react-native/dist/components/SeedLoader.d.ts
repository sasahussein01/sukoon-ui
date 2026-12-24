import React from 'react';
import { type ViewStyle } from 'react-native';
export interface SeedLoaderProps {
    size?: number;
    label?: string;
    style?: ViewStyle;
    testID?: string;
}
/**
 * Seed Bloom loader: a breathing golden seed with petals orbiting it —
 * Sukoon's calm alternative to a spinner.
 */
export declare function SeedLoader({ size, label, style, testID }: SeedLoaderProps): React.JSX.Element;
