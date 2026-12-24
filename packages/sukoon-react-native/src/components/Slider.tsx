import React, { useMemo, useRef, useState } from 'react';
import {
  PanResponder,
  StyleSheet,
  Text,
  View,
  type LayoutChangeEvent,
  type ViewStyle,
} from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { sukoonShadow } from '../theme/tokens';
import { SeedDot } from './SeedDot';

export interface SliderProps {
  value: number;
  onValueChange: (value: number) => void;
  minimumValue?: number;
  maximumValue?: number;
  step?: number;
  disabled?: boolean;
  /** Show the current value in a small bubble above the thumb. */
  showValue?: boolean;
  formatValue?: (value: number) => string;
  style?: ViewStyle;
  accessibilityLabel?: string;
  testID?: string;
}

const THUMB = 30;

/**
 * Sukoon slider — custom PanResponder implementation (no native deps).
 * Sculpted thumb with a golden seed heart; in RTL the value grows from the
 * right (start) side, matching Arabic reading direction.
 */
export function Slider({
  value,
  onValueChange,
  minimumValue = 0,
  maximumValue = 1,
  step,
  disabled = false,
  showValue = false,
  formatValue,
  style,
  accessibilityLabel,
  testID,
}: SliderProps) {
  const { colors, typography, fontFamily, isRTL } = useSukoonTheme();
  const [width, setWidth] = useState(0);
  const [dragging, setDragging] = useState(false);

  const range = maximumValue - minimumValue || 1;
  const fraction = Math.max(0, Math.min(1, (value - minimumValue) / range));

  // Latest props for the gesture handler without recreating it.
  const latest = useRef({ minimumValue, maximumValue, step, disabled, isRTL, onValueChange });
  latest.current = { minimumValue, maximumValue, step, disabled, isRTL, onValueChange };
  const widthRef = useRef(0);

  const panResponder = useMemo(
    () =>
      PanResponder.create({
        onStartShouldSetPanResponder: () => !latest.current.disabled,
        onMoveShouldSetPanResponder: () => !latest.current.disabled,
        onPanResponderGrant: (e) => {
          setDragging(true);
          updateFromX(e.nativeEvent.locationX);
        },
        onPanResponderMove: (e) => updateFromX(e.nativeEvent.locationX),
        onPanResponderRelease: () => setDragging(false),
        onPanResponderTerminate: () => setDragging(false),
      }),
    [],
  );

  function updateFromX(x: number) {
    const w = widthRef.current;
    if (w <= 0) return;
    const { minimumValue: min, maximumValue: max, step: st, isRTL: rtl, onValueChange: cb } =
      latest.current;
    let f = Math.max(0, Math.min(1, x / w));
    if (rtl) f = 1 - f;
    let next = min + f * (max - min);
    if (st && st > 0) next = Math.round(next / st) * st;
    next = Math.max(min, Math.min(max, next));
    cb(next);
  }

  const onLayout = (e: LayoutChangeEvent) => {
    const w = e.nativeEvent.layout.width;
    widthRef.current = w;
    setWidth(w);
  };

  const usable = Math.max(0, width - THUMB);
  const thumbStart = fraction * usable; // distance from the start edge
  const thumbLeft = isRTL ? usable - thumbStart : thumbStart;
  const fillWidth = fraction * width;

  const adjust = (dir: 1 | -1) => {
    const delta = step && step > 0 ? step : range / 20;
    onValueChange(Math.max(minimumValue, Math.min(maximumValue, value + dir * delta)));
  };

  return (
    <View
      testID={testID}
      accessibilityRole="adjustable"
      accessibilityLabel={accessibilityLabel}
      accessibilityValue={{ min: minimumValue, max: maximumValue, now: value }}
      accessibilityState={{ disabled }}
      accessibilityActions={[{ name: 'increment' }, { name: 'decrement' }]}
      onAccessibilityAction={(e) => {
        if (e.nativeEvent.actionName === 'increment') adjust(1);
        if (e.nativeEvent.actionName === 'decrement') adjust(-1);
      }}
      style={[styles.root, { opacity: disabled ? 0.45 : 1 }, style]}
      onLayout={onLayout}
      {...panResponder.panHandlers}
    >
      {showValue ? (
        <View
          style={[
            styles.bubble,
            {
              left: Math.max(0, Math.min(width - 52, thumbLeft + THUMB / 2 - 26)),
              backgroundColor: colors.inverseSurface,
              opacity: dragging ? 1 : 0.92,
            },
          ]}
        >
          <Text style={[typography.labelMedium, { color: colors.onInverseSurface, fontFamily }]}>
            {formatValue ? formatValue(value) : String(Math.round(value * 100) / 100)}
          </Text>
        </View>
      ) : null}
      <View style={[styles.track, { backgroundColor: colors.surfaceContainerHighest }]}>
        <View
          style={[
            styles.fill,
            {
              width: fillWidth,
              backgroundColor: colors.primary,
              ...(isRTL ? { right: 0 } : { left: 0 }),
            },
          ]}
        />
      </View>
      <View
        style={[
          styles.thumb,
          sukoonShadow('raised', colors.shadow),
          {
            left: thumbLeft,
            backgroundColor: colors.surfaceContainerLowest,
            borderColor: colors.primary,
            transform: [{ scale: dragging ? 1.18 : 1 }],
          },
        ]}
      >
        <SeedDot size={10} />
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  root: { height: 56, justifyContent: 'center' },
  track: { height: 10, borderRadius: 999, overflow: 'hidden' },
  fill: { position: 'absolute', top: 0, bottom: 0, borderRadius: 999 },
  thumb: {
    position: 'absolute',
    width: THUMB,
    height: THUMB,
    borderRadius: THUMB / 2,
    borderWidth: 2.5,
    alignItems: 'center',
    justifyContent: 'center',
  },
  bubble: {
    position: 'absolute',
    top: -6,
    width: 52,
    paddingVertical: 4,
    borderRadius: 999,
    alignItems: 'center',
  },
});
