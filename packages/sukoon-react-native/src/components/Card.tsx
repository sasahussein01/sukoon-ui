import React, { type ReactNode } from 'react';
import { Pressable, StyleSheet, View, type ViewStyle } from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { petalRadius, type PetalSize } from '../theme/petal';
import { sukoonShadow } from '../theme/tokens';
import { SeedDot } from './SeedDot';

export type CardVariant = 'elevated' | 'filled' | 'outlined' | 'tonal';

export interface CardProps {
  children: ReactNode;
  variant?: CardVariant;
  petal?: PetalSize;
  padding?: number;
  onPress?: () => void;
  /** Golden seed dot tucked into the seed corner. */
  seedCorner?: boolean;
  style?: ViewStyle;
  accessibilityLabel?: string;
  testID?: string;
}

/** Petal-cornered Sukoon card with whisper-soft elevation. */
export function Card({
  children,
  variant = 'elevated',
  petal = 'medium',
  padding = 20,
  onPress,
  seedCorner = false,
  style,
  accessibilityLabel,
  testID,
}: CardProps) {
  const { colors, isRTL } = useSukoonTheme();

  const bg =
    variant === 'filled'
      ? colors.surfaceContainer
      : variant === 'tonal'
        ? colors.primaryContainer
        : colors.surfaceContainerLowest;

  const content = (
    <>
      {children}
      {seedCorner ? (
        <SeedDot
          size={8}
          style={{
            position: 'absolute',
            bottom: 14,
            ...(isRTL ? { right: 14 } : { left: 14 }),
          }}
        />
      ) : null}
    </>
  );

  const cardStyle: ViewStyle = {
    ...petalRadius(petal, isRTL),
    backgroundColor: bg,
    padding,
    borderWidth: variant === 'outlined' ? 1 : 0,
    borderColor: colors.outlineVariant,
    ...(variant === 'elevated' ? sukoonShadow('card', colors.shadow) : null),
  };

  if (onPress) {
    return (
      <Pressable
        testID={testID}
        accessibilityRole="button"
        accessibilityLabel={accessibilityLabel}
        onPress={onPress}
        style={({ pressed }) => [cardStyle, { opacity: pressed ? 0.88 : 1 }, style]}
      >
        {content}
      </Pressable>
    );
  }
  return (
    <View testID={testID} style={[cardStyle, styles.base, style]}>
      {content}
    </View>
  );
}

const styles = StyleSheet.create({ base: {} });
