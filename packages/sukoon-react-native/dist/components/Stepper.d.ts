import React from 'react';
import { type ViewStyle } from 'react-native';
export interface StepperProps {
    value: number;
    onChange: (value: number) => void;
    minimumValue?: number;
    maximumValue?: number;
    step?: number;
    formatValue?: (value: number) => string;
    disabled?: boolean;
    style?: ViewStyle;
    accessibilityLabel?: string;
    testID?: string;
}
/** Quantity stepper in a floating pill; seed dot marks the value. */
export declare function Stepper({ value, onChange, minimumValue, maximumValue, step, formatValue, disabled, style, accessibilityLabel, testID, }: StepperProps): React.JSX.Element;
