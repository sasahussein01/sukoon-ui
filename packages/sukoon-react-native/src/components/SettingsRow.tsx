import React, { type ReactNode } from 'react';
import { Pressable, StyleSheet, Text, View, type ViewStyle } from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { petalRadiusCustom } from '../theme/petal';

export interface SettingsRowProps {
  title: string;
  subtitle?: string;
  icon?: ReactNode;
  /** Trailing node (Toggle, value text…). Defaults to a chevron when pressable. */
  trailing?: ReactNode;
  onPress?: () => void;
  destructive?: boolean;
  disabled?: boolean;
  style?: ViewStyle;
  testID?: string;
}

/** Settings list row: tonal petal icon tile, title/subtitle, trailing slot. */
export function SettingsRow({
  title,
  subtitle,
  icon,
  trailing,
  onPress,
  destructive = false,
  disabled = false,
  style,
  testID,
}: SettingsRowProps) {
  const { colors, typography, fontFamily, isRTL } = useSukoonTheme();

  const content = (
    <>
      {icon ? (
        <View
          style={[
            styles.iconTile,
            petalRadiusCustom(16, 7, isRTL),
            {
              backgroundColor: destructive
                ? colors.errorContainer
                : colors.primaryContainer,
            },
          ]}
        >
          {icon}
        </View>
      ) : null}
      <View style={styles.textWrap}>
        <Text
          style={[
            typography.bodyLarge,
            {
              color: destructive ? colors.error : colors.onSurface,
              fontFamily,
              fontWeight: '500',
            },
          ]}
        >
          {title}
        </Text>
        {subtitle ? (
          <Text
            style={[typography.bodySmall, { color: colors.onSurfaceVariant, fontFamily }]}
          >
            {subtitle}
          </Text>
        ) : null}
      </View>
      {trailing ??
        (onPress ? (
          <Text style={{ color: colors.outline, fontSize: 20 }}>{isRTL ? '‹' : '›'}</Text>
        ) : null)}
    </>
  );

  if (onPress) {
    return (
      <Pressable
        testID={testID}
        accessibilityRole="button"
        accessibilityLabel={title}
        accessibilityState={{ disabled }}
        disabled={disabled}
        onPress={onPress}
        style={({ pressed }) => [
          styles.row,
          {
            backgroundColor: pressed ? colors.surfaceContainerLow : 'transparent',
            opacity: disabled ? 0.5 : 1,
          },
          style,
        ]}
      >
        {content}
      </Pressable>
    );
  }
  return (
    <View testID={testID} style={[styles.row, { opacity: disabled ? 0.5 : 1 }, style]}>
      {content}
    </View>
  );
}

const styles = StyleSheet.create({
  row: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 14,
    minHeight: 64,
    paddingHorizontal: 14,
    paddingVertical: 10,
    borderRadius: 20,
  },
  iconTile: {
    width: 44,
    height: 44,
    alignItems: 'center',
    justifyContent: 'center',
  },
  textWrap: { flex: 1, gap: 2 },
});
