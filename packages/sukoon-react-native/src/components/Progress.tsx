import React, { useEffect, useRef, useState, type ReactNode } from 'react';
import { Animated, StyleSheet, Text, View, type ViewStyle } from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { sukoonMotion } from '../theme/tokens';
import { SeedDot } from './SeedDot';

function useAnimatedFraction(progress: number): number {
  const clamped = Math.max(0, Math.min(1, progress));
  const anim = useRef(new Animated.Value(clamped)).current;
  const [display, setDisplay] = useState(clamped);
  useEffect(() => {
    const id = anim.addListener(({ value }) => setDisplay(value));
    Animated.timing(anim, {
      toValue: clamped,
      duration: sukoonMotion.duration.settle,
      easing: sukoonMotion.easing.travel,
      useNativeDriver: false,
    }).start();
    return () => anim.removeListener(id);
  }, [anim, clamped]);
  return display;
}

export interface ProgressBarProps {
  /** 0..1 */
  progress: number;
  height?: number;
  color?: string;
  /** Golden seed dot riding the fill edge. Default true. */
  seedTip?: boolean;
  style?: ViewStyle;
  accessibilityLabel?: string;
  testID?: string;
}

/** Calm progress bar; fill grows from the start side (right in RTL). */
export function ProgressBar({
  progress,
  height = 10,
  color,
  seedTip = true,
  style,
  accessibilityLabel,
  testID,
}: ProgressBarProps) {
  const { colors, isRTL } = useSukoonTheme();
  const display = useAnimatedFraction(progress);
  return (
    <View
      testID={testID}
      accessibilityRole="progressbar"
      accessibilityLabel={accessibilityLabel}
      accessibilityValue={{ min: 0, max: 100, now: Math.round(progress * 100) }}
      style={[
        styles.track,
        { height, borderRadius: height / 2, backgroundColor: colors.surfaceContainerHighest },
        style,
      ]}
    >
      <View
        style={{
          position: 'absolute',
          top: 0,
          bottom: 0,
          width: `${display * 100}%`,
          borderRadius: height / 2,
          backgroundColor: color ?? colors.primary,
          ...(isRTL ? { right: 0 } : { left: 0 }),
        }}
      />
      {seedTip && display > 0.02 ? (
        <SeedDot
          size={height * 0.62}
          style={{
            position: 'absolute',
            top: height * 0.19,
            ...(isRTL
              ? { right: `${display * 100}%`, marginRight: -height * 0.31 }
              : { left: `${display * 100}%`, marginLeft: -height * 0.31 }),
          }}
        />
      ) : null}
    </View>
  );
}

export interface ProgressRingProps {
  /** 0..1 */
  progress: number;
  size?: number;
  strokeWidth?: number;
  color?: string;
  /** Center content; defaults to the percentage. */
  children?: ReactNode;
  style?: ViewStyle;
  accessibilityLabel?: string;
  testID?: string;
}

const SEGMENTS = 60;

/**
 * Progress ring without SVG: 60 small rounded segments arranged by
 * rotate/translate transforms — smooth arc, zero dependencies.
 */
export function ProgressRing({
  progress,
  size = 96,
  strokeWidth = 9,
  color,
  children,
  style,
  accessibilityLabel,
  testID,
}: ProgressRingProps) {
  const { colors, typography, fontFamily } = useSukoonTheme();
  const display = useAnimatedFraction(progress);
  const radius = size / 2 - strokeWidth / 2;
  const segLength = (2 * Math.PI * radius) / SEGMENTS + 1.5;
  const activeCount = Math.round(display * SEGMENTS);

  return (
    <View
      testID={testID}
      accessibilityRole="progressbar"
      accessibilityLabel={accessibilityLabel}
      accessibilityValue={{ min: 0, max: 100, now: Math.round(progress * 100) }}
      style={[{ width: size, height: size }, style]}
    >
      {Array.from({ length: SEGMENTS }, (_, i) => (
        <View
          key={i}
          style={{
            position: 'absolute',
            left: size / 2 - strokeWidth / 2,
            top: size / 2 - segLength / 2,
            width: strokeWidth,
            height: segLength,
            borderRadius: strokeWidth / 2,
            backgroundColor:
              i < activeCount ? (color ?? colors.primary) : colors.surfaceContainerHighest,
            transform: [
              { rotate: `${(i / SEGMENTS) * 360}deg` },
              { translateY: -radius },
            ],
          }}
        />
      ))}
      <View style={styles.center}>
        {children ?? (
          <Text style={[typography.titleMedium, { color: colors.onSurface, fontFamily }]}>
            {`${Math.round(display * 100)}٪`}
          </Text>
        )}
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  track: { overflow: 'hidden', width: '100%' },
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
