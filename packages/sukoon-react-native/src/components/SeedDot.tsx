import React, { useEffect, useRef } from 'react';
import { Animated, View, type ViewStyle } from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { sukoonMotion } from '../theme/tokens';

export interface SeedDotProps {
  size?: number;
  color?: string;
  /** Gentle breathing pulse (Seed Bloom heartbeat). */
  pulse?: boolean;
  style?: ViewStyle;
}

/** The golden seed dot — Sukoon's signature mark. */
export function SeedDot({ size = 8, color, pulse = false, style }: SeedDotProps) {
  const { colors } = useSukoonTheme();
  const scale = useRef(new Animated.Value(1)).current;

  useEffect(() => {
    if (!pulse) return;
    const loop = Animated.loop(
      Animated.sequence([
        Animated.timing(scale, {
          toValue: 1.45,
          duration: 900,
          easing: sukoonMotion.easing.inOut,
          useNativeDriver: true,
        }),
        Animated.timing(scale, {
          toValue: 1,
          duration: 900,
          easing: sukoonMotion.easing.inOut,
          useNativeDriver: true,
        }),
      ]),
    );
    loop.start();
    return () => loop.stop();
  }, [pulse, scale]);

  const dot: ViewStyle = {
    width: size,
    height: size,
    borderRadius: size / 2,
    backgroundColor: color ?? colors.seedDot,
  };
  if (!pulse) return <View style={[dot, style]} />;
  return <Animated.View style={[dot, { transform: [{ scale }] }, style]} />;
}
