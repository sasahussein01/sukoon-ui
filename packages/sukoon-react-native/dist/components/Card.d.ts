import React, { type ReactNode } from 'react';
import { type ViewStyle } from 'react-native';
import { type PetalSize } from '../theme/petal';
export type CardVariant = 'elevated' | 'filled' | 'outlined' | 'tonal';
export interface CardProps {
    children: ReactNode;
    variant?: CardVariant;
    petal?: PetalSize;
    padding?: number;
    onPress?: () => void;
    /** Golden seed dot tucked into the seed corner. */
    seedCorner?: boolean;
    style?: ViewStyle;
    accessibilityLabel?: string;
    testID?: string;
}
/** Petal-cornered Sukoon card with whisper-soft elevation. */
export declare function Card({ children, variant, petal, padding, onPress, seedCorner, style, accessibilityLabel, testID, }: CardProps): React.JSX.Element;
