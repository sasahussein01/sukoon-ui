import React, { type ReactNode } from 'react';
import { Pressable, StyleSheet, Text, TextInput, View, type ViewStyle } from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { petalRadiusCustom } from '../theme/petal';
import { sukoonShadow } from '../theme/tokens';

export interface SearchBarProps {
  value: string;
  onChangeText: (text: string) => void;
  placeholder?: string;
  icon?: ReactNode;
  onSubmitEditing?: () => void;
  autoFocus?: boolean;
  style?: ViewStyle;
  testID?: string;
}

/** Floating pill search bar with a petal seed corner and clear action. */
export function SearchBar({
  value,
  onChangeText,
  placeholder = 'ابحث…',
  icon,
  onSubmitEditing,
  autoFocus,
  style,
  testID,
}: SearchBarProps) {
  const { colors, typography, fontFamily, isRTL } = useSukoonTheme();
  return (
    <View
      style={[
        styles.bar,
        petalRadiusCustom(999, 16, isRTL),
        sukoonShadow('card', colors.shadow),
        { backgroundColor: colors.surfaceContainerLowest },
        style,
      ]}
    >
      {icon ?? (
        <Text style={{ fontSize: 20, color: colors.onSurfaceVariant }}>{'⌕'}</Text>
      )}
      <TextInput
        testID={testID}
        accessibilityLabel={placeholder}
        value={value}
        onChangeText={onChangeText}
        placeholder={placeholder}
        placeholderTextColor={colors.onSurfaceVariant}
        returnKeyType="search"
        onSubmitEditing={onSubmitEditing}
        autoFocus={autoFocus}
        style={[
          typography.bodyLarge,
          {
            flex: 1,
            color: colors.onSurface,
            fontFamily,
            textAlign: isRTL ? 'right' : 'left',
            paddingVertical: 10,
          },
        ]}
      />
      {value.length > 0 ? (
        <Pressable
          accessibilityRole="button"
          accessibilityLabel="مسح البحث"
          hitSlop={10}
          onPress={() => onChangeText('')}
          style={[styles.clear, { backgroundColor: colors.surfaceContainer }]}
        >
          <Text style={{ color: colors.onSurfaceVariant, fontSize: 14, lineHeight: 16 }}>
            {'✕'}
          </Text>
        </Pressable>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  bar: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: 10,
    minHeight: 54,
    paddingHorizontal: 18,
  },
  clear: {
    width: 26,
    height: 26,
    borderRadius: 13,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
