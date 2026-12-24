import React, { useEffect, useRef } from 'react';
import { Animated, Easing, StyleSheet, Text, View, type ViewStyle } from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { SeedDot } from './SeedDot';

export interface SeedLoaderProps {
  size?: number;
  label?: string;
  style?: ViewStyle;
  testID?: string;
}

const PETALS = 6;

/**
 * Seed Bloom loader: a breathing golden seed with petals orbiting it —
 * Sukoon's calm alternative to a spinner.
 */
export function SeedLoader({ size = 56, label, style, testID }: SeedLoaderProps) {
  const { colors, typography, fontFamily } = useSukoonTheme();
  const rotate = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    const loop = Animated.loop(
      Animated.timing(rotate, {
        toValue: 1,
        duration: 2400,
        easing: Easing.linear,
        useNativeDriver: true,
      }),
    );
    loop.start();
    return () => loop.stop();
  }, [rotate]);

  const orbit = size / 2 - 7;
  return (
    <View
      testID={testID}
      accessibilityRole="progressbar"
      accessibilityLabel={label ?? 'جارٍ التحميل'}
      style={[styles.root, style]}
    >
      <View style={{ width: size, height: size }}>
        <Animated.View
          style={{
            width: size,
            height: size,
            transform: [
              {
                rotate: rotate.interpolate({
                  inputRange: [0, 1],
                  outputRange: ['0deg', '360deg'],
                }),
              },
            ],
          }}
        >
          {Array.from({ length: PETALS }, (_, i) => {
            const angle = (i / PETALS) * Math.PI * 2;
            const dotSize = 7 - (i % 3);
            return (
              <View
                key={i}
                style={{
                  position: 'absolute',
                  left: size / 2 + Math.cos(angle) * orbit - dotSize / 2,
                  top: size / 2 + Math.sin(angle) * orbit - dotSize / 2,
                  width: dotSize,
                  height: dotSize,
                  borderRadius: dotSize / 2,
                  backgroundColor: i % 2 === 0 ? colors.primary : colors.seedDot,
                  opacity: 0.45 + (i / PETALS) * 0.55,
                }}
              />
            );
          })}
        </Animated.View>
        <View style={styles.center}>
          <SeedDot size={size * 0.2} pulse />
        </View>
      </View>
      {label ? (
        <Text style={[typography.bodyMedium, { color: colors.onSurfaceVariant, fontFamily }]}>
          {label}
        </Text>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  root: { alignItems: 'center', gap: 12 },
  center: {
    position: 'absolute',
    top: 0,
    left: 0,
    right: 0,
    bottom: 0,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
