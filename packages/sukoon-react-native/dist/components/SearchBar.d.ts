import React, { type ReactNode } from 'react';
import { type ViewStyle } from 'react-native';
export interface SearchBarProps {
    value: string;
    onChangeText: (text: string) => void;
    placeholder?: string;
    icon?: ReactNode;
    onSubmitEditing?: () => void;
    autoFocus?: boolean;
    style?: ViewStyle;
    testID?: string;
}
/** Floating pill search bar with a petal seed corner and clear action. */
export declare function SearchBar({ value, onChangeText, placeholder, icon, onSubmitEditing, autoFocus, style, testID, }: SearchBarProps): React.JSX.Element;
