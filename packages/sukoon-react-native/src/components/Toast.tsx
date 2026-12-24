import React, { useCallback, useEffect, useRef, useState } from 'react';
import { Animated, Pressable, StyleSheet, Text, View } from 'react-native';
import {
  useSukoonOverlay,
  useSukoonTheme,
  type ToastOptions,
  type ToastState,
} from '../theme/context';
import { sukoonMotion, sukoonShadow } from '../theme/tokens';
import { SeedDot } from './SeedDot';

export type { ToastOptions, ToastVariant } from '../theme/context';
export { useToast } from '../theme/context';

function ToastPill({
  options,
  leaving,
  onDismiss,
}: {
  options: ToastOptions;
  leaving: boolean;
  onDismiss: () => void;
}) {
  const { colors, typography, fontFamily } = useSukoonTheme();
  const enter = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    Animated.timing(enter, {
      toValue: leaving ? 0 : 1,
      duration: leaving ? 200 : sukoonMotion.duration.bloom,
      easing: leaving ? sukoonMotion.easing.travel : sukoonMotion.easing.bloom,
      useNativeDriver: true,
    }).start();
  }, [enter, leaving]);

  useEffect(() => {
    const t = setTimeout(onDismiss, options.duration ?? 3200);
    return () => clearTimeout(t);
  }, [onDismiss, options.duration]);

  const dotColor =
    options.variant === 'success'
      ? colors.inversePrimary
      : options.variant === 'error'
        ? colors.error
        : colors.seedDot;

  return (
    <Animated.View
      style={{
        opacity: enter,
        transform: [
          {
            translateY: enter.interpolate({
              inputRange: [0, 1],
              outputRange: [32, 0],
            }),
          },
          {
            scale: enter.interpolate({ inputRange: [0, 1], outputRange: [0.92, 1] }),
          },
        ],
      }}
      pointerEvents={leaving ? 'none' : 'auto'}
    >
      <Pressable
        accessibilityRole="alert"
        accessibilityLabel={options.message}
        onPress={onDismiss}
        style={[
          styles.pill,
          sukoonShadow('floating', colors.shadow),
          { backgroundColor: colors.inverseSurface },
        ]}
      >
        {options.icon ?? <SeedDot size={9} color={dotColor} />}
        <Text
          style={[
            typography.bodyMedium,
            { color: colors.onInverseSurface, fontFamily, flexShrink: 1 },
          ]}
        >
          {options.message}
        </Text>
        {options.actionLabel ? (
          <Pressable
            accessibilityRole="button"
            onPress={() => {
              options.onAction?.();
              onDismiss();
            }}
            hitSlop={8}
          >
            <Text
              style={[
                typography.labelLarge,
                { color: colors.inversePrimary, fontFamily },
              ]}
            >
              {options.actionLabel}
            </Text>
          </Pressable>
        ) : null}
      </Pressable>
    </Animated.View>
  );
}

/** Rendered automatically by SukoonProvider; use `useToast().show(...)`. */
export function SukoonToastHost() {
  const { toast, hideToast } = useSukoonOverlay();
  const [rendered, setRendered] = useState<ToastState | null>(null);
  const [leaving, setLeaving] = useState(false);

  useEffect(() => {
    if (toast) {
      setRendered(toast);
      setLeaving(false);
    } else if (rendered) {
      setLeaving(true);
      const t = setTimeout(() => {
        setRendered(null);
        setLeaving(false);
      }, 220);
      return () => clearTimeout(t);
    }
    return undefined;
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [toast]);

  const dismiss = useCallback(() => hideToast(), [hideToast]);
  if (!rendered) return null;
  return (
    <View style={styles.host} pointerEvents="box-none">
      <ToastPill key={rendered.id} options={rendered} leaving={leaving} onDismiss={dismiss} />
    </View>
  );
}

export interface ToastProps extends ToastOptions {
  visible: boolean;
  onDismiss?: () => void;
  /** Distance from the bottom of the screen. Default 28. */
  bottom?: number;
}

/** Declarative toast pill (for app-wide use prefer `useToast()`). */
export function Toast({ visible, onDismiss, bottom = 28, ...options }: ToastProps) {
  if (!visible) return null;
  return (
    <View style={[styles.host, { bottom }]} pointerEvents="box-none">
      <ToastPill options={options} leaving={false} onDismiss={() => onDismiss?.()} />
    </View>
  );
}

const styles = StyleSheet.create({
  host: {
    position: 'absolute',
    bottom: 28,
    left: 16,
    right: 16,
    alignItems: 'center',
    zIndex: 1000,
    elevation: 10,
  },
  pill: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
    borderRadius: 999,
    paddingHorizontal: 18,
    paddingVertical: 13,
    maxWidth: 480,
  },
});
