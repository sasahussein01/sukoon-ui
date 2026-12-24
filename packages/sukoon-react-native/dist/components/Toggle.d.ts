import React from 'react';
import { type ViewStyle } from 'react-native';
export interface ToggleProps {
    value: boolean;
    onValueChange: (value: boolean) => void;
    label?: string;
    disabled?: boolean;
    style?: ViewStyle;
    accessibilityLabel?: string;
    testID?: string;
}
/** Sukoon toggle: sculpted thumb carrying the golden seed when on. */
export declare function Toggle({ value, onValueChange, label, disabled, style, accessibilityLabel, testID, }: ToggleProps): React.JSX.Element;
