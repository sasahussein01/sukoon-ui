import React, { useEffect, useMemo, useRef, type ReactNode } from 'react';
import {
  Animated,
  Modal,
  PanResponder,
  Pressable,
  StyleSheet,
  Text,
  View,
  useWindowDimensions,
} from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { sukoonMotion, sukoonShadow } from '../theme/tokens';
import { SeedDot } from './SeedDot';

export interface SheetProps {
  visible: boolean;
  onClose: () => void;
  title?: string;
  children: ReactNode;
  /** Fraction of screen height cap. Default 0.85. */
  maxHeightRatio?: number;
  testID?: string;
}

/**
 * Bottom sheet: petal top corners, drag handle with seed dot, drag-down to
 * dismiss, Seed Bloom entrance. Built on Modal + Animated (no native deps).
 */
export function Sheet({
  visible,
  onClose,
  title,
  children,
  maxHeightRatio = 0.85,
  testID,
}: SheetProps) {
  const { colors, typography, fontFamily } = useSukoonTheme();
  const { height } = useWindowDimensions();
  const translateY = useRef(new Animated.Value(height)).current;
  const onCloseRef = useRef(onClose);
  onCloseRef.current = onClose;

  useEffect(() => {
    if (visible) {
      translateY.setValue(height * 0.6);
      Animated.timing(translateY, {
        toValue: 0,
        duration: sukoonMotion.duration.settle,
        easing: sukoonMotion.easing.bloom,
        useNativeDriver: true,
      }).start();
    }
  }, [height, translateY, visible]);

  const panResponder = useMemo(
    () =>
      PanResponder.create({
        onMoveShouldSetPanResponder: (_, g) => Math.abs(g.dy) > 6,
        onPanResponderMove: (_, g) => {
          if (g.dy > 0) translateY.setValue(g.dy);
        },
        onPanResponderRelease: (_, g) => {
          if (g.dy > 110 || g.vy > 0.6) {
            Animated.timing(translateY, {
              toValue: height,
              duration: 220,
              easing: sukoonMotion.easing.travel,
              useNativeDriver: true,
            }).start(() => onCloseRef.current());
          } else {
            Animated.timing(translateY, {
              toValue: 0,
              duration: sukoonMotion.duration.bloom,
              easing: sukoonMotion.easing.bloom,
              useNativeDriver: true,
            }).start();
          }
        },
      }),
    [height, translateY],
  );

  return (
    <Modal
      visible={visible}
      transparent
      animationType="fade"
      onRequestClose={onClose}
      statusBarTranslucent
    >
      <View style={styles.root}>
        <Pressable
          style={[StyleSheet.absoluteFill, { backgroundColor: `${colors.scrim}99` }]}
          onPress={onClose}
          accessibilityLabel="إغلاق"
        />
        <Animated.View
          testID={testID}
          style={[
            styles.sheet,
            sukoonShadow('overlay', colors.shadow),
            {
              backgroundColor: colors.surfaceContainerLowest,
              maxHeight: height * maxHeightRatio,
              transform: [{ translateY }],
            },
          ]}
        >
          <View {...panResponder.panHandlers} style={styles.handleZone}>
            <View style={[styles.handle, { backgroundColor: colors.outlineVariant }]} />
            {title ? (
              <View style={styles.titleRow}>
                <SeedDot size={8} />
                <Text style={[typography.titleLarge, { color: colors.onSurface, fontFamily }]}>
                  {title}
                </Text>
              </View>
            ) : null}
          </View>
          <View style={styles.body}>{children}</View>
        </Animated.View>
      </View>
    </Modal>
  );
}

const styles = StyleSheet.create({
  root: { flex: 1, justifyContent: 'flex-end' },
  sheet: {
    borderTopLeftRadius: 36,
    borderTopRightRadius: 36,
    paddingHorizontal: 22,
    paddingBottom: 30,
  },
  handleZone: { paddingTop: 12, paddingBottom: 8, alignItems: 'center' },
  handle: { width: 44, height: 5, borderRadius: 999 },
  titleRow: {
    flexDirection: 'row',
    alignItems: 'center',
    alignSelf: 'stretch',
    gap: 9,
    marginTop: 14,
  },
  body: { paddingTop: 8 },
});
