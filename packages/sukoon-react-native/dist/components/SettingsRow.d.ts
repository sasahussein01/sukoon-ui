import React, { type ReactNode } from 'react';
import { type ViewStyle } from 'react-native';
export interface SettingsRowProps {
    title: string;
    subtitle?: string;
    icon?: ReactNode;
    /** Trailing node (Toggle, value text…). Defaults to a chevron when pressable. */
    trailing?: ReactNode;
    onPress?: () => void;
    destructive?: boolean;
    disabled?: boolean;
    style?: ViewStyle;
    testID?: string;
}
/** Settings list row: tonal petal icon tile, title/subtitle, trailing slot. */
export declare function SettingsRow({ title, subtitle, icon, trailing, onPress, destructive, disabled, style, testID, }: SettingsRowProps): React.JSX.Element;
