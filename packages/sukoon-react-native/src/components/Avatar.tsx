import React from 'react';
import { Image, StyleSheet, Text, View, type ViewStyle } from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { petalRadiusCustom } from '../theme/petal';

export interface AvatarProps {
  /** Image URI; falls back to initials from `name`. */
  uri?: string;
  name?: string;
  size?: number;
  /** Presence dot: 'online' | 'away' | 'offline'. */
  presence?: 'online' | 'away' | 'offline';
  style?: ViewStyle;
  testID?: string;
}

function initials(name?: string): string {
  if (!name) return '؟';
  const parts = name.trim().split(/\s+/).filter(Boolean);
  if (parts.length === 0) return '؟';
  if (parts.length === 1) return parts[0]!.slice(0, 2);
  return `${parts[0]![0] ?? ''}${parts[1]![0] ?? ''}`;
}

/** Petal-cornered avatar with initials fallback and presence seed dot. */
export function Avatar({ uri, name, size = 48, presence, style, testID }: AvatarProps) {
  const { colors, fontFamily, isRTL } = useSukoonTheme();
  const presenceColor =
    presence === 'online'
      ? colors.primary
      : presence === 'away'
        ? colors.seedDot
        : colors.outline;

  return (
    <View testID={testID} style={[{ width: size, height: size }, style]}>
      <View
        style={[
          styles.face,
          petalRadiusCustom(size / 2, size / 5, isRTL),
          { width: size, height: size, backgroundColor: colors.primaryContainer },
        ]}
      >
        {uri ? (
          <Image
            source={{ uri }}
            accessibilityLabel={name}
            style={{ width: size, height: size }}
            resizeMode="cover"
          />
        ) : (
          <Text
            style={{
              color: colors.onPrimaryContainer,
              fontFamily,
              fontSize: size * 0.36,
              fontWeight: '600',
            }}
          >
            {initials(name)}
          </Text>
        )}
      </View>
      {presence ? (
        <View
          style={[
            styles.presence,
            {
              width: size * 0.28,
              height: size * 0.28,
              borderRadius: size * 0.14,
              backgroundColor: presenceColor,
              borderColor: colors.surface,
            },
          ]}
        />
      ) : null}
    </View>
  );
}

export interface BadgeProps {
  count?: number | string;
  /** Just a dot, no count. */
  dot?: boolean;
  color?: string;
  style?: ViewStyle;
}

/** Small count/dot badge in the seed gold (or error) role. */
export function Badge({ count, dot = false, color, style }: BadgeProps) {
  const { colors, fontFamily } = useSukoonTheme();
  const label =
    typeof count === 'number' && count > 99 ? '99+' : count !== undefined ? String(count) : '';
  if (dot || label === '') {
    return (
      <View
        style={[
          { width: 10, height: 10, borderRadius: 5, backgroundColor: color ?? colors.seedDot },
          style,
        ]}
      />
    );
  }
  return (
    <View style={[styles.badge, { backgroundColor: color ?? colors.error }, style]}>
      <Text style={{ color: colors.onError, fontFamily, fontSize: 11, fontWeight: '700' }}>
        {label}
      </Text>
    </View>
  );
}

const styles = StyleSheet.create({
  face: { alignItems: 'center', justifyContent: 'center', overflow: 'hidden' },
  presence: {
    position: 'absolute',
    bottom: 0,
    end: 0,
    borderWidth: 2,
  },
  badge: {
    minWidth: 20,
    height: 20,
    borderRadius: 999,
    paddingHorizontal: 6,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
