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

export interface SegmentedOption {
  key: string;
  label: string;
  icon?: ReactNode;
}

export interface SegmentedProps {
  options: SegmentedOption[];
  value: string;
  onChange: (key: string) => void;
  style?: ViewStyle;
  testID?: string;
}

/** Segmented control with a travelling raised pill indicator. */
export function Segmented({ options, value, onChange, style, testID }: SegmentedProps) {
  const { colors, typography, fontFamily, isRTL } = useSukoonTheme();
  const [width, setWidth] = useState(0);
  const activeIndex = Math.max(0, options.findIndex((o) => o.key === value));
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
  const itemWidth = options.length > 0 ? (width - 8) / options.length : 0;
  const indicatorX = anim.interpolate({
    inputRange: options.map((_, i) => i),
    outputRange: options.map((_, i) =>
      isRTL ? 4 + (options.length - 1 - i) * itemWidth : 4 + i * itemWidth,
    ),
  });

  return (
    <View
      testID={testID}
      onLayout={onLayout}
      style={[styles.root, { backgroundColor: colors.surfaceContainer }, style]}
    >
      {width > 0 ? (
        <Animated.View
          style={[
            styles.indicator,
            sukoonShadow('card', colors.shadow),
            {
              width: itemWidth,
              backgroundColor: colors.surfaceContainerLowest,
              transform: [{ translateX: indicatorX }],
            },
          ]}
        />
      ) : null}
      {options.map((option) => {
        const active = option.key === value;
        return (
          <Pressable
            key={option.key}
            accessibilityRole="tab"
            accessibilityLabel={option.label}
            accessibilityState={{ selected: active }}
            onPress={() => onChange(option.key)}
            style={styles.item}
          >
            {option.icon}
            <Text
              numberOfLines={1}
              style={[
                typography.labelLarge,
                {
                  color: active ? colors.primary : colors.onSurfaceVariant,
                  fontFamily,
                },
              ]}
            >
              {option.label}
            </Text>
          </Pressable>
        );
      })}
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flexDirection: 'row', borderRadius: 999, padding: 4 },
  indicator: {
    position: 'absolute',
    top: 4,
    bottom: 4,
    left: 0,
    borderRadius: 999,
  },
  item: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 6,
    minHeight: 42,
    paddingHorizontal: 10,
  },
});
