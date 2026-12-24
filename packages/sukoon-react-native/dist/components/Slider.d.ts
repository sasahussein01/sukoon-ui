import React from 'react';
import { type ViewStyle } from 'react-native';
export interface SliderProps {
    value: number;
    onValueChange: (value: number) => void;
    minimumValue?: number;
    maximumValue?: number;
    step?: number;
    disabled?: boolean;
    /** Show the current value in a small bubble above the thumb. */
    showValue?: boolean;
    formatValue?: (value: number) => string;
    style?: ViewStyle;
    accessibilityLabel?: string;
    testID?: string;
}
/**
 * Sukoon slider — custom PanResponder implementation (no native deps).
 * Sculpted thumb with a golden seed heart; in RTL the value grows from the
 * right (start) side, matching Arabic reading direction.
 */
export declare function Slider({ value, onValueChange, minimumValue, maximumValue, step, disabled, showValue, formatValue, style, accessibilityLabel, testID, }: SliderProps): React.JSX.Element;
