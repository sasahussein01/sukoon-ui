import React, { useEffect, useRef, type ReactNode } from 'react';
import { Animated, Modal, Pressable, StyleSheet, Text, View } from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { petalRadius } from '../theme/petal';
import { sukoonMotion, sukoonShadow } from '../theme/tokens';
import { Button } from './Button';
import { SeedDot } from './SeedDot';

export interface DialogProps {
  visible: boolean;
  title: string;
  message?: string;
  children?: ReactNode;
  confirmLabel?: string;
  cancelLabel?: string;
  destructive?: boolean;
  onConfirm?: () => void;
  onCancel?: () => void;
  /** Tap outside to dismiss. Default true. */
  dismissible?: boolean;
  testID?: string;
}

/** Petal dialog with Seed Bloom entrance (contract → bloom → settle). */
export function Dialog({
  visible,
  title,
  message,
  children,
  confirmLabel = 'تأكيد',
  cancelLabel,
  destructive = false,
  onConfirm,
  onCancel,
  dismissible = true,
  testID,
}: DialogProps) {
  const { colors, typography, fontFamily, isRTL } = useSukoonTheme();
  const anim = useRef(new Animated.Value(0)).current;

  useEffect(() => {
    if (visible) {
      anim.setValue(0);
      Animated.timing(anim, {
        toValue: 1,
        duration: sukoonMotion.duration.settle,
        easing: sukoonMotion.easing.bloom,
        useNativeDriver: true,
      }).start();
    }
  }, [anim, visible]);

  return (
    <Modal
      visible={visible}
      transparent
      animationType="fade"
      onRequestClose={onCancel}
      statusBarTranslucent
    >
      <Pressable
        style={[styles.backdrop, { backgroundColor: `${colors.scrim}99` }]}
        onPress={dismissible ? onCancel : undefined}
        accessibilityLabel="إغلاق"
      >
        <Animated.View
          testID={testID}
          style={[
            styles.card,
            petalRadius('large', isRTL),
            sukoonShadow('overlay', colors.shadow),
            {
              backgroundColor: colors.surfaceContainerLowest,
              opacity: anim,
              transform: [
                {
                  scale: anim.interpolate({
                    inputRange: [0, 1],
                    outputRange: [0.88, 1],
                  }),
                },
                {
                  translateY: anim.interpolate({
                    inputRange: [0, 1],
                    outputRange: [18, 0],
                  }),
                },
              ],
            },
          ]}
        >
          <Pressable onPress={() => undefined}>
            <View style={styles.titleRow}>
              <SeedDot size={9} color={destructive ? colors.error : colors.seedDot} />
              <Text
                style={[typography.titleLarge, { color: colors.onSurface, fontFamily, flex: 1 }]}
              >
                {title}
              </Text>
            </View>
            {message ? (
              <Text
                style={[
                  typography.bodyLarge,
                  { color: colors.onSurfaceVariant, fontFamily, marginTop: 10 },
                ]}
              >
                {message}
              </Text>
            ) : null}
            {children}
            <View style={styles.actions}>
              {cancelLabel ? (
                <Button label={cancelLabel} variant="text" onPress={onCancel} />
              ) : null}
              <Button
                label={confirmLabel}
                variant={destructive ? 'gold' : 'filled'}
                onPress={onConfirm}
              />
            </View>
          </Pressable>
        </Animated.View>
      </Pressable>
    </Modal>
  );
}

const styles = StyleSheet.create({
  backdrop: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    padding: 24,
  },
  card: { width: '100%', maxWidth: 440, padding: 26 },
  titleRow: { flexDirection: 'row', alignItems: 'center', gap: 10 },
  actions: {
    flexDirection: 'row',
    justifyContent: 'flex-end',
    alignItems: 'center',
    gap: 10,
    marginTop: 24,
  },
});
