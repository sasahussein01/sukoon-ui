import React, { useState, type ReactNode } from 'react';
import {
  StyleSheet,
  Text,
  TextInput,
  View,
  type KeyboardTypeOptions,
  type ViewStyle,
} from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { petalRadius } from '../theme/petal';
import { SeedDot } from './SeedDot';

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
export function TextField({
  label,
  value,
  onChangeText,
  placeholder,
  helperText,
  errorText,
  icon,
  trailing,
  secureTextEntry,
  keyboardType,
  multiline,
  editable = true,
  autoCapitalize,
  onSubmitEditing,
  style,
  testID,
}: TextFieldProps) {
  const { colors, typography, fontFamily, isRTL } = useSukoonTheme();
  const [focused, setFocused] = useState(false);
  const hasError = !!errorText;

  return (
    <View style={style}>
      {label ? (
        <View style={styles.labelRow}>
          {focused || hasError ? (
            <SeedDot size={6} color={hasError ? colors.error : colors.seedDot} />
          ) : null}
          <Text
            style={[
              typography.labelLarge,
              {
                color: hasError ? colors.error : colors.onSurfaceVariant,
                fontFamily,
              },
            ]}
          >
            {label}
          </Text>
        </View>
      ) : null}
      <View
        style={[
          styles.field,
          petalRadius('small', isRTL),
          {
            backgroundColor: colors.surfaceContainerLow,
            borderColor: hasError
              ? colors.error
              : focused
                ? colors.primary
                : colors.outlineVariant,
            borderWidth: focused || hasError ? 1.6 : 1,
            opacity: editable ? 1 : 0.55,
            alignItems: multiline ? 'flex-start' : 'center',
          },
        ]}
      >
        {icon}
        <TextInput
          testID={testID}
          accessibilityLabel={label ?? placeholder}
          value={value}
          onChangeText={onChangeText}
          placeholder={placeholder}
          placeholderTextColor={colors.onSurfaceVariant}
          secureTextEntry={secureTextEntry}
          keyboardType={keyboardType}
          multiline={multiline}
          editable={editable}
          autoCapitalize={autoCapitalize}
          onSubmitEditing={onSubmitEditing}
          onFocus={() => setFocused(true)}
          onBlur={() => setFocused(false)}
          style={[
            typography.bodyLarge,
            styles.input,
            {
              color: colors.onSurface,
              fontFamily,
              textAlign: isRTL ? 'right' : 'left',
              minHeight: multiline ? 96 : undefined,
              paddingTop: multiline ? 14 : 0,
            },
          ]}
        />
        {trailing}
      </View>
      {errorText || helperText ? (
        <Text
          style={[
            typography.bodySmall,
            {
              color: hasError ? colors.error : colors.onSurfaceVariant,
              fontFamily,
              marginTop: 6,
              marginStart: 6,
            },
          ]}
        >
          {errorText ?? helperText}
        </Text>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  labelRow: { flexDirection: 'row', alignItems: 'center', gap: 6, marginBottom: 8, marginStart: 4 },
  field: {
    flexDirection: 'row',
    gap: 10,
    minHeight: 56,
    paddingHorizontal: 18,
    paddingVertical: 6,
  },
  input: { flex: 1, paddingVertical: 8 },
});
