import React from 'react';
import { Pressable, StyleSheet, Text, View, type ViewStyle } from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { SeedDot } from './SeedDot';

export interface SectionHeaderProps {
  title: string;
  subtitle?: string;
  actionLabel?: string;
  onAction?: () => void;
  style?: ViewStyle;
  testID?: string;
}

/** Section title with the golden seed marker and an optional action. */
export function SectionHeader({
  title,
  subtitle,
  actionLabel,
  onAction,
  style,
  testID,
}: SectionHeaderProps) {
  const { colors, typography, fontFamily } = useSukoonTheme();
  return (
    <View testID={testID} style={[styles.root, style]}>
      <View style={styles.textWrap}>
        <View style={styles.titleRow}>
          <SeedDot size={8} />
          <Text style={[typography.titleLarge, { color: colors.onSurface, fontFamily }]}>
            {title}
          </Text>
        </View>
        {subtitle ? (
          <Text
            style={[
              typography.bodyMedium,
              { color: colors.onSurfaceVariant, fontFamily, marginStart: 18 },
            ]}
          >
            {subtitle}
          </Text>
        ) : null}
      </View>
      {actionLabel ? (
        <Pressable
          accessibilityRole="button"
          accessibilityLabel={actionLabel}
          onPress={onAction}
          hitSlop={8}
        >
          <Text style={[typography.labelLarge, { color: colors.primary, fontFamily }]}>
            {actionLabel}
          </Text>
        </Pressable>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  root: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  textWrap: { flex: 1, gap: 3 },
  titleRow: { flexDirection: 'row', alignItems: 'center', gap: 10 },
});
