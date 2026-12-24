import React from 'react';
import { type ViewStyle } from 'react-native';
export interface SectionHeaderProps {
    title: string;
    subtitle?: string;
    actionLabel?: string;
    onAction?: () => void;
    style?: ViewStyle;
    testID?: string;
}
/** Section title with the golden seed marker and an optional action. */
export declare function SectionHeader({ title, subtitle, actionLabel, onAction, style, testID, }: SectionHeaderProps): React.JSX.Element;
