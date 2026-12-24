import React, { useEffect, useRef, useState, type ReactNode } from 'react';
import {
  Animated,
  Pressable,
  StyleSheet,
  Text,
  View,
  type LayoutChangeEvent,
  type ViewStyle,
} from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { sukoonMotion, sukoonShadow } from '../theme/tokens';
import { Badge } from './Avatar';
import { SeedDot } from './SeedDot';

export interface BottomNavItem {
  key: string;
  label: string;
  /** Icon node, or a render function receiving the active state. */
  icon: ReactNode | ((active: boolean) => ReactNode);
  badge?: number | string;
}

export interface BottomNavProps {
  items: BottomNavItem[];
  activeKey: string;
  onChange: (key: string) => void;
  /** Float above content (absolute, bottom inset). Default true. */
  floating?: boolean;
  style?: ViewStyle;
  testID?: string;
}

/**
 * Floating pill bottom navigation. The active tab blooms into a tonal pill
 * with the golden seed dot; the indicator travels with Seed Bloom motion.
 */
export function BottomNav({
  items,
  activeKey,
  onChange,
  floating = true,
  style,
  testID,
}: BottomNavProps) {
  const { colors, typography, fontFamily, isRTL } = useSukoonTheme();
  const [width, setWidth] = useState(0);
  const activeIndex = Math.max(0, items.findIndex((i) => i.key === activeKey));
  const anim = useRef(new Animated.Value(activeIndex)).current;

  useEffect(() => {
    Animated.timing(anim, {
      toValue: activeIndex,
      duration: sukoonMotion.duration.travel,
      easing: sukoonMotion.easing.bloom,
      useNativeDriver: true,
    }).start();
  }, [activeIndex, anim]);

  const onLayout = (e: LayoutChangeEvent) => setWidth(e.nativeEvent.layout.width);
  const itemWidth = items.length > 0 ? (width - 16) / items.length : 0;
  // Indicator x from the physical left; in RTL the first item sits at right.
  const indicatorX = anim.interpolate({
    inputRange: items.map((_, i) => i),
    outputRange: items.map((_, i) =>
      isRTL ? 8 + (items.length - 1 - i) * itemWidth : 8 + i * itemWidth,
    ),
  });

  return (
    <View
      testID={testID}
      onLayout={onLayout}
      style={[
        styles.bar,
        floating ? styles.floating : null,
        sukoonShadow('floating', colors.shadow),
        { backgroundColor: colors.surfaceContainerLowest },
        style,
      ]}
    >
      {width > 0 ? (
        <Animated.View
          style={[
            styles.indicator,
            {
              width: itemWidth - 6,
              backgroundColor: colors.primaryContainer,
              transform: [{ translateX: Animated.add(indicatorX, 3) }],
            },
          ]}
        />
      ) : null}
      {items.map((item) => {
        const active = item.key === activeKey;
        return (
          <Pressable
            key={item.key}
            accessibilityRole="tab"
            accessibilityLabel={item.label}
            accessibilityState={{ selected: active }}
            onPress={() => onChange(item.key)}
            style={styles.item}
          >
            <View>
              {typeof item.icon === 'function' ? item.icon(active) : item.icon}
              {item.badge !== undefined ? (
                <View style={styles.badgeWrap}>
                  <Badge count={item.badge} />
                </View>
              ) : null}
            </View>
            <Text
              numberOfLines={1}
              style={[
                typography.labelMedium,
                {
                  color: active ? colors.onPrimaryContainer : colors.onSurfaceVariant,
                  fontFamily,
                },
              ]}
            >
              {item.label}
            </Text>
            {active ? <SeedDot size={5} /> : <View style={{ height: 5 }} />}
          </Pressable>
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  bar: {
    flexDirection: 'row',
    borderRadius: 999,
    paddingHorizontal: 8,
    paddingVertical: 8,
    alignItems: 'stretch',
  },
  floating: {
    position: 'absolute',
    bottom: 22,
    left: 20,
    right: 20,
    zIndex: 100,
    elevation: 8,
  },
  indicator: {
    position: 'absolute',
    top: 8,
    bottom: 8,
    left: 0,
    borderRadius: 999,
  },
  item: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    gap: 3,
    paddingVertical: 6,
    minHeight: 56,
  },
  badgeWrap: { position: 'absolute', top: -6, end: -12 },
});
