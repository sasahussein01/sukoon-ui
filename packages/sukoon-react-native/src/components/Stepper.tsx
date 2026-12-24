import React from 'react';
import { Pressable, StyleSheet, Text, View, type ViewStyle } from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { SeedDot } from './SeedDot';

export interface StepperProps {
  value: number;
  onChange: (value: number) => void;
  minimumValue?: number;
  maximumValue?: number;
  step?: number;
  formatValue?: (value: number) => string;
  disabled?: boolean;
  style?: ViewStyle;
  accessibilityLabel?: string;
  testID?: string;
}

/** Quantity stepper in a floating pill; seed dot marks the value. */
export function Stepper({
  value,
  onChange,
  minimumValue = 0,
  maximumValue = Number.MAX_SAFE_INTEGER,
  step = 1,
  formatValue,
  disabled = false,
  style,
  accessibilityLabel,
  testID,
}: StepperProps) {
  const { colors, typography, fontFamily } = useSukoonTheme();
  const canDecrement = !disabled && value > minimumValue;
  const canIncrement = !disabled && value < maximumValue;

  const button = (glyph: string, enabled: boolean, onPress: () => void, label: string) => (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={label}
      accessibilityState={{ disabled: !enabled }}
      disabled={!enabled}
      onPress={onPress}
      style={({ pressed }) => [
        styles.button,
        {
          backgroundColor: enabled ? colors.primaryContainer : colors.surfaceContainer,
          opacity: enabled ? (pressed ? 0.8 : 1) : 0.45,
          transform: [{ scale: pressed && enabled ? 0.92 : 1 }],
        },
      ]}
    >
      <Text
        style={{
          color: colors.onPrimaryContainer,
          fontFamily,
          fontSize: 20,
          fontWeight: '600',
          lineHeight: 24,
        }}
      >
        {glyph}
      </Text>
    </Pressable>
  );

  return (
    <View
      testID={testID}
      accessibilityLabel={accessibilityLabel}
      style={[
        styles.root,
        { backgroundColor: colors.surfaceContainerLow, opacity: disabled ? 0.55 : 1 },
        style,
      ]}
    >
      {button('−', canDecrement, () => onChange(Math.max(minimumValue, value - step)), 'إنقاص')}
      <View style={styles.valueWrap}>
        <Text
          style={[typography.titleMedium, { color: colors.onSurface, fontFamily }]}
          accessibilityLiveRegion="polite"
        >
          {formatValue ? formatValue(value) : String(value)}
        </Text>
        <SeedDot size={5} />
      </View>
      {button('+', canIncrement, () => onChange(Math.min(maximumValue, value + step)), 'زيادة')}
    </View>
  );
}

const styles = StyleSheet.create({
  root: {
    flexDirection: 'row',
    alignItems: 'center',
    alignSelf: 'flex-start',
    gap: 6,
    borderRadius: 999,
    padding: 5,
  },
  button: {
    width: 40,
    height: 40,
    borderRadius: 999,
    alignItems: 'center',
    justifyContent: 'center',
  },
  valueWrap: { minWidth: 52, alignItems: 'center', gap: 2 },
});
