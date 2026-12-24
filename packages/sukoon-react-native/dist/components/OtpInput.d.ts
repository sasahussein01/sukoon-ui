import React from 'react';
import { type ViewStyle } from 'react-native';
export interface OtpInputProps {
    value: string;
    onChange: (code: string) => void;
    length?: number;
    onComplete?: (code: string) => void;
    error?: boolean;
    autoFocus?: boolean;
    style?: ViewStyle;
    testID?: string;
}
/** One-time-code input: petal cells, seed dot marks the active cell. */
export declare function OtpInput({ value, onChange, length, onComplete, error, autoFocus, style, testID, }: OtpInputProps): React.JSX.Element;
