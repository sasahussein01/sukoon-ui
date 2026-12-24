import React, { type ReactNode } from 'react';
import { type ViewStyle } from 'react-native';
export interface SegmentedOption {
    key: string;
    label: string;
    icon?: ReactNode;
}
export interface SegmentedProps {
    options: SegmentedOption[];
    value: string;
    onChange: (key: string) => void;
    style?: ViewStyle;
    testID?: string;
}
/** Segmented control with a travelling raised pill indicator. */
export declare function Segmented({ options, value, onChange, style, testID }: SegmentedProps): React.JSX.Element;
