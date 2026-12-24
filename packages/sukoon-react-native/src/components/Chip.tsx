import React, { type ReactNode } from 'react';
import { Pressable, StyleSheet, Text, type ViewStyle } from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { petalRadiusCustom } from '../theme/petal';
import { SeedDot } from './SeedDot';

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
export function Chip({ label, selected = false, onPress, icon, disabled, style, testID }: ChipProps) {
  const { colors, typography, fontFamily, isRTL } = useSukoonTheme();
  return (
    <Pressable
      testID={testID}
      accessibilityRole="button"
      accessibilityLabel={label}
      accessibilityState={{ selected, disabled: !!disabled }}
      disabled={disabled}
      onPress={onPress}
      style={({ pressed }) => [
        styles.chip,
        petalRadiusCustom(999, 12, isRTL),
        {
          backgroundColor: selected ? colors.primaryContainer : colors.surfaceContainerLow,
          borderColor: selected ? 'transparent' : colors.outlineVariant,
          opacity: disabled ? 0.45 : pressed ? 0.85 : 1,
        },
        style,
      ]}
    >
      {selected ? <SeedDot size={7} /> : icon}
      <Text
        style={[
          typography.labelLarge,
          {
            color: selected ? colors.onPrimaryContainer : colors.onSurfaceVariant,
            fontFamily,
          },
        ]}
      >
        {label}
      </Text>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  chip: {
    flexDirection: 'row',
    alignItems: 'center',
    alignSelf: 'flex-start',
    gap: 7,
    minHeight: 38,
    paddingHorizontal: 16,
    paddingVertical: 8,
    borderWidth: 1,
  },
});
