import React from 'react';
import { type ViewStyle } from 'react-native';
export interface RatingProps {
    value: number;
    /** Omit for a read-only rating. */
    onChange?: (value: number) => void;
    max?: number;
    size?: number;
    style?: ViewStyle;
    accessibilityLabel?: string;
    testID?: string;
}
/** Golden-star rating. Tapping the current value again clears it. */
export declare function Rating({ value, onChange, max, size, style, accessibilityLabel, testID, }: RatingProps): React.JSX.Element;
