import React, { type ReactNode } from 'react';
import { type KeyboardTypeOptions, type ViewStyle } from 'react-native';
export interface TextFieldProps {
    label?: string;
    value: string;
    onChangeText: (text: string) => void;
    placeholder?: string;
    helperText?: string;
    errorText?: string;
    icon?: ReactNode;
    trailing?: ReactNode;
    secureTextEntry?: boolean;
    keyboardType?: KeyboardTypeOptions;
    multiline?: boolean;
    editable?: boolean;
    autoCapitalize?: 'none' | 'sentences' | 'words' | 'characters';
    onSubmitEditing?: () => void;
    style?: ViewStyle;
    testID?: string;
}
/** Sukoon text field: petal corners, focus ring in primary, seed dot marker. */
export declare function TextField({ label, value, onChangeText, placeholder, helperText, errorText, icon, trailing, secureTextEntry, keyboardType, multiline, editable, autoCapitalize, onSubmitEditing, style, testID, }: TextFieldProps): React.JSX.Element;
