import React, { useRef, type ReactNode } from 'react';
import {
  ActivityIndicator,
  Animated,
  Pressable,
  StyleSheet,
  Text,
  type ViewStyle,
} from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { petalRadius } from '../theme/petal';
import { sukoonMotion, sukoonShadow } from '../theme/tokens';
import { SeedDot } from './SeedDot';

export type ButtonVariant = 'filled' | 'tonal' | 'outlined' | 'text' | 'gold';
export type ButtonSize = 'small' | 'medium' | 'large';

export interface ButtonProps {
  label: string;
  onPress?: () => void;
  variant?: ButtonVariant;
  size?: ButtonSize;
  icon?: ReactNode;
  trailingIcon?: ReactNode;
  /** Golden seed dot before the label. Default true on filled/gold. */
  seedDot?: boolean;
  loading?: boolean;
  disabled?: boolean;
  fullWidth?: boolean;
  style?: ViewStyle;
  accessibilityLabel?: string;
  testID?: string;
}

const HEIGHT: Record<ButtonSize, number> = { small: 40, medium: 52, large: 60 };
const PADDING: Record<ButtonSize, number> = { small: 16, medium: 22, large: 28 };

/**
 * Sukoon button: petal corners, golden seed dot, soft-clay press scale
 * (anticipation contract → bloom settle, Seed Bloom motion).
 */
export function Button({
  label,
  onPress,
  variant = 'filled',
  size = 'medium',
  icon,
  trailingIcon,
  seedDot,
  loading = false,
  disabled = false,
  fullWidth = false,
  style,
  accessibilityLabel,
  testID,
}: ButtonProps) {
  const { colors, typography, fontFamily, isRTL } = useSukoonTheme();
  const scale = useRef(new Animated.Value(1)).current;
  const isDisabled = disabled || loading;

  const palette: Record<ButtonVariant, { bg: string; fg: string; border?: string }> = {
    filled: { bg: colors.primary, fg: colors.onPrimary },
    tonal: { bg: colors.primaryContainer, fg: colors.onPrimaryContainer },
    outlined: { bg: 'transparent', fg: colors.primary, border: colors.outline },
    text: { bg: 'transparent', fg: colors.primary },
    gold: { bg: colors.tertiary, fg: colors.onTertiary },
  };
  const { bg, fg, border } = palette[variant];
  const showDot = seedDot ?? (variant === 'filled' || variant === 'gold');

  const press = (to: number, duration: number) =>
    Animated.timing(scale, {
      toValue: to,
      duration,
      easing: to < 1 ? sukoonMotion.easing.press : sukoonMotion.easing.bloom,
      useNativeDriver: true,
    }).start();

  return (
    <Animated.View
      style={[
        { transform: [{ scale }], alignSelf: fullWidth ? 'stretch' : 'flex-start' },
        style,
      ]}
    >
      <Pressable
        testID={testID}
        accessibilityRole="button"
        accessibilityLabel={accessibilityLabel ?? label}
        accessibilityState={{ disabled: isDisabled, busy: loading }}
        disabled={isDisabled}
        onPress={onPress}
        onPressIn={() => press(0.965, sukoonMotion.duration.anticipation)}
        onPressOut={() => press(1, sukoonMotion.duration.bloom)}
        style={[
          styles.base,
          petalRadius('small', isRTL),
          variant === 'filled' || variant === 'gold'
            ? sukoonShadow('raised', colors.shadow)
            : null,
          {
            height: HEIGHT[size],
            paddingHorizontal: PADDING[size],
            backgroundColor: bg,
            borderWidth: border ? 1.2 : 0,
            borderColor: border,
            opacity: isDisabled ? 0.45 : 1,
          },
        ]}
      >
        {loading ? (
          <ActivityIndicator color={fg} size="small" />
        ) : (
          <>
            {showDot ? <SeedDot size={7} color={colors.seedDot} /> : null}
            {icon}
            <Text
              style={[
                size === 'large' ? typography.titleMedium : typography.labelLarge,
                { color: fg, fontFamily },
              ]}
            >
              {label}
            </Text>
            {trailingIcon}
          </>
        )}
      </Pressable>
    </Animated.View>
  );
}

const styles = StyleSheet.create({
  base: {
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    gap: 9,
  },
});
