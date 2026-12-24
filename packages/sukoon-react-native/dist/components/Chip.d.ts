import React, { type ReactNode } from 'react';
import { type ViewStyle } from 'react-native';
export interface ChipProps {
    label: string;
    selected?: boolean;
    onPress?: () => void;
    icon?: ReactNode;
    disabled?: boolean;
    style?: ViewStyle;
    testID?: string;
}
/** Filter/assist chip; selection blooms into the primary container + seed. */
export declare function Chip({ label, selected, onPress, icon, disabled, style, testID }: ChipProps): React.JSX.Element;
