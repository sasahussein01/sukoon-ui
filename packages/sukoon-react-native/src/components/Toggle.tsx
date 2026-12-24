import React, { useEffect, useRef } from 'react';
import { Animated, Pressable, StyleSheet, Text, View, type ViewStyle } from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { sukoonMotion, sukoonShadow } from '../theme/tokens';
import { SeedDot } from './SeedDot';

export interface ToggleProps {
  value: boolean;
  onValueChange: (value: boolean) => void;
  label?: string;
  disabled?: boolean;
  style?: ViewStyle;
  accessibilityLabel?: string;
  testID?: string;
}

const TRACK_W = 58;
const TRACK_H = 34;
const THUMB = 26;
const TRAVEL = TRACK_W - THUMB - 8;

/** Sukoon toggle: sculpted thumb carrying the golden seed when on. */
export function Toggle({
  value,
  onValueChange,
  label,
  disabled = false,
  style,
  accessibilityLabel,
  testID,
}: ToggleProps) {
  const { colors, typography, fontFamily, isRTL } = useSukoonTheme();
  const anim = useRef(new Animated.Value(value ? 1 : 0)).current;

  useEffect(() => {
    Animated.timing(anim, {
      toValue: value ? 1 : 0,
      duration: sukoonMotion.duration.bloom,
      easing: sukoonMotion.easing.bloom,
      useNativeDriver: false,
    }).start();
  }, [anim, value]);

  // Thumb rests at the start side when off, travels to the end side when on.
  const startX = isRTL ? TRAVEL + 4 : 4;
  const endX = isRTL ? 4 : TRAVEL + 4;
  const translateX = anim.interpolate({
    inputRange: [0, 1],
    outputRange: [startX, endX],
  });
  const trackColor = anim.interpolate({
    inputRange: [0, 1],
    outputRange: [colors.surfaceContainerHighest, colors.primary],
  });

  return (
    <Pressable
      testID={testID}
      accessibilityRole="switch"
      accessibilityLabel={accessibilityLabel ?? label}
      accessibilityState={{ checked: value, disabled }}
      disabled={disabled}
      onPress={() => onValueChange(!value)}
      style={[styles.row, { opacity: disabled ? 0.45 : 1 }, style]}
    >
      {label ? (
        <Text style={[typography.bodyLarge, { color: colors.onSurface, fontFamily, flex: 1 }]}>
          {label}
        </Text>
      ) : null}
      <Animated.View
        style={[
          styles.track,
          {
            backgroundColor: trackColor,
            borderColor: value ? 'transparent' : colors.outlineVariant,
          },
        ]}
      >
        <Animated.View
          style={[
            styles.thumb,
            sukoonShadow('card', colors.shadow),
            {
              transform: [
                { translateX },
                {
                  scale: anim.interpolate({
                    inputRange: [0, 0.5, 1],
                    outputRange: [1, 1.12, 1],
                  }),
                },
              ],
              backgroundColor: value ? colors.onPrimary : colors.surfaceContainerLowest,
            },
          ]}
        >
          {value ? <SeedDot size={8} /> : null}
        </Animated.View>
      </Animated.View>
      {!label ? <View /> : null}
    </Pressable>
  );
}

const styles = StyleSheet.create({
  row: { flexDirection: 'row', alignItems: 'center', gap: 14, minHeight: 48 },
  track: {
    width: TRACK_W,
    height: TRACK_H,
    borderRadius: 999,
    borderWidth: 1,
    justifyContent: 'center',
  },
  thumb: {
    position: 'absolute',
    width: THUMB,
    height: THUMB,
    borderRadius: THUMB / 2,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
