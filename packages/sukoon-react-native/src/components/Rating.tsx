import React from 'react';
import { Pressable, StyleSheet, Text, View, type ViewStyle } from 'react-native';
import { useSukoonTheme } from '../theme/context';

export interface RatingProps {
  value: number;
  /** Omit for a read-only rating. */
  onChange?: (value: number) => void;
  max?: number;
  size?: number;
  style?: ViewStyle;
  accessibilityLabel?: string;
  testID?: string;
}

/** Golden-star rating. Tapping the current value again clears it. */
export function Rating({
  value,
  onChange,
  max = 5,
  size = 30,
  style,
  accessibilityLabel,
  testID,
}: RatingProps) {
  const { colors } = useSukoonTheme();
  const stars = Array.from({ length: max }, (_, i) => i + 1);
  return (
    <View
      testID={testID}
      accessibilityRole={onChange ? 'adjustable' : 'text'}
      accessibilityLabel={accessibilityLabel ?? `التقييم ${value} من ${max}`}
      accessibilityValue={{ min: 0, max, now: value }}
      style={[styles.row, style]}
    >
      {stars.map((star) => {
        const filled = star <= Math.round(value);
        const glyph = (
          <Text
            style={{
              fontSize: size,
              lineHeight: size + 6,
              color: filled ? colors.seedDot : colors.outlineVariant,
            }}
          >
            {'★'}
          </Text>
        );
        if (!onChange) return <View key={star}>{glyph}</View>;
        return (
          <Pressable
            key={star}
            accessibilityRole="button"
            accessibilityLabel={`${star} نجوم`}
            hitSlop={4}
            onPress={() => onChange(star === value ? 0 : star)}
            style={({ pressed }) => ({ transform: [{ scale: pressed ? 1.25 : 1 }] })}
          >
            {glyph}
          </Pressable>
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row', alignItems: 'center', gap: 4 },
});
