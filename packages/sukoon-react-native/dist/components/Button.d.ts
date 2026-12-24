import React, { type ReactNode } from 'react';
import { type ViewStyle } from 'react-native';
export type ButtonVariant = 'filled' | 'tonal' | 'outlined' | 'text' | 'gold';
export type ButtonSize = 'small' | 'medium' | 'large';
export interface ButtonProps {
    label: string;
    onPress?: () => void;
    variant?: ButtonVariant;
    size?: ButtonSize;
    icon?: ReactNode;
    trailingIcon?: ReactNode;
    /** Golden seed dot before the label. Default true on filled/gold. */
    seedDot?: boolean;
    loading?: boolean;
    disabled?: boolean;
    fullWidth?: boolean;
    style?: ViewStyle;
    accessibilityLabel?: string;
    testID?: string;
}
/**
 * Sukoon button: petal corners, golden seed dot, soft-clay press scale
 * (anticipation contract → bloom settle, Seed Bloom motion).
 */
export declare function Button({ label, onPress, variant, size, icon, trailingIcon, seedDot, loading, disabled, fullWidth, style, accessibilityLabel, testID, }: ButtonProps): React.JSX.Element;
