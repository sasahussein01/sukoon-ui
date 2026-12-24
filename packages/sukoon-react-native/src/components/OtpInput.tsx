import React, { useRef, type ComponentRef } from 'react';
import {
  Pressable,
  StyleSheet,
  Text,
  TextInput,
  View,
  type ViewStyle,
} from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { petalRadius } from '../theme/petal';
import { SeedDot } from './SeedDot';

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

/** Convert Arabic-Indic digits (٠١٢٣…) to ASCII so pasted codes just work. */
function normalizeDigits(text: string): string {
  return text
    .replace(/[٠-٩]/g, (d) => String('٠١٢٣٤٥٦٧٨٩'.indexOf(d)))
    .replace(/[^0-9]/g, '');
}

/** One-time-code input: petal cells, seed dot marks the active cell. */
export function OtpInput({
  value,
  onChange,
  length = 6,
  onComplete,
  error = false,
  autoFocus,
  style,
  testID,
}: OtpInputProps) {
  const { colors, typography, fontFamily, isRTL } = useSukoonTheme();
  const inputRef = useRef<ComponentRef<typeof TextInput>>(null);
  const activeIndex = Math.min(value.length, length - 1);

  const handleChange = (text: string) => {
    const code = normalizeDigits(text).slice(0, length);
    onChange(code);
    if (code.length === length) onComplete?.(code);
  };

  return (
    <Pressable
      testID={testID}
      accessibilityLabel="رمز التحقق"
      onPress={() => inputRef.current?.focus()}
      style={[styles.row, style]}
    >
      {Array.from({ length }, (_, i) => {
        const digit = value[i];
        const active = i === activeIndex && value.length < length;
        return (
          <View
            key={i}
            style={[
              styles.cell,
              petalRadius('small', isRTL),
              {
                backgroundColor: colors.surfaceContainerLow,
                borderColor: error
                  ? colors.error
                  : active
                    ? colors.primary
                    : colors.outlineVariant,
                borderWidth: active || error ? 1.8 : 1,
              },
            ]}
          >
            {digit ? (
              <Text
                style={[
                  typography.headlineMedium,
                  { color: colors.onSurface, fontFamily },
                ]}
              >
                {digit}
              </Text>
            ) : active ? (
              <SeedDot size={8} pulse />
            ) : (
              <View
                style={{
                  width: 8,
                  height: 8,
                  borderRadius: 4,
                  backgroundColor: colors.outlineVariant,
                }}
              />
            )}
          </View>
        );
      })}
      <TextInput
        ref={inputRef}
        value={value}
        onChangeText={handleChange}
        keyboardType="number-pad"
        textContentType="oneTimeCode"
        autoComplete="sms-otp"
        autoFocus={autoFocus}
        caretHidden
        style={styles.hidden}
        accessibilityLabel="رمز التحقق"
      />
    </Pressable>
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row', gap: 10, justifyContent: 'center' },
  cell: {
    width: 52,
    height: 62,
    alignItems: 'center',
    justifyContent: 'center',
  },
  hidden: { position: 'absolute', width: 1, height: 1, opacity: 0 },
});
