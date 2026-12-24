import React, {
  forwardRef,
  useCallback,
  useEffect,
  useImperativeHandle,
  useRef,
  useState,
} from 'react';
import {
  Animated,
  Pressable,
  StyleSheet,
  Text,
  View,
  useWindowDimensions,
} from 'react-native';
import {
  useSukoonOverlay,
  useSukoonTheme,
  type IslandOptions,
  type IslandState,
} from '../theme/context';
import { sukoonMotion, sukoonShadow } from '../theme/tokens';
import { SeedDot } from './SeedDot';

export type { IslandOptions } from '../theme/context';
export { useIsland } from '../theme/context';

export interface IslandHandle {
  show: (options: IslandOptions) => void;
  hide: () => void;
  expand: () => void;
  collapse: () => void;
}

function IslandPill({
  options,
  leaving,
  onDismiss,
}: {
  options: IslandOptions;
  leaving: boolean;
  onDismiss: () => void;
}) {
  const { colors, typography, fontFamily } = useSukoonTheme();
  const { width: windowWidth } = useWindowDimensions();
  const [expanded, setExpanded] = useState(!!options.expanded);
  const enter = useRef(new Animated.Value(0)).current;
  const expandAnim = useRef(new Animated.Value(options.expanded ? 1 : 0)).current;

  const hasDetail = !!(options.message || options.expandedContent);
  const expandedWidth = Math.min(windowWidth - 32, 430);
  const collapsedWidth = Math.min(expandedWidth, 200);
  const expandedHeight =
    58 + (options.message ? 38 : 0) + (options.expandedContent ? 72 : 0);

  useEffect(() => {
    Animated.timing(enter, {
      toValue: leaving ? 0 : 1,
      duration: leaving ? 200 : sukoonMotion.duration.bloom,
      easing: leaving ? sukoonMotion.easing.travel : sukoonMotion.easing.bloom,
      useNativeDriver: false,
    }).start();
  }, [enter, leaving]);

  useEffect(() => {
    Animated.timing(expandAnim, {
      toValue: expanded ? 1 : 0,
      duration: sukoonMotion.duration.settle,
      easing: sukoonMotion.easing.bloom,
      useNativeDriver: false,
    }).start();
  }, [expandAnim, expanded]);

  useEffect(() => {
    const duration = options.duration ?? 3600;
    if (duration <= 0) return;
    const t = setTimeout(onDismiss, duration);
    return () => clearTimeout(t);
  }, [onDismiss, options.duration]);

  const width = expandAnim.interpolate({
    inputRange: [0, 1],
    outputRange: [collapsedWidth, expandedWidth],
  });
  const height = expandAnim.interpolate({
    inputRange: [0, 1],
    outputRange: [48, expandedHeight],
  });
  const borderRadius = expandAnim.interpolate({
    inputRange: [0, 1],
    outputRange: [999, 32],
  });

  return (
    <Animated.View
      style={[
        styles.wrap,
        {
          opacity: enter,
          transform: [
            {
              translateY: enter.interpolate({
                inputRange: [0, 1],
                outputRange: [-24, 0],
              }),
            },
            {
              scale: enter.interpolate({
                inputRange: [0, 1],
                outputRange: [0.86, 1],
              }),
            },
          ],
        },
      ]}
      pointerEvents={leaving ? 'none' : 'auto'}
    >
      <Pressable
        accessibilityRole="button"
        accessibilityLabel={options.title}
        onPress={() => {
          if (hasDetail && !expanded) setExpanded(true);
          else if (options.onPress) options.onPress();
          else if (hasDetail) setExpanded(false);
        }}
        onLongPress={onDismiss}
      >
        <Animated.View
          style={[
            styles.pill,
            sukoonShadow('floating', colors.shadow),
            {
              width,
              height,
              borderRadius,
              backgroundColor: colors.inverseSurface,
            },
          ]}
        >
          <View style={styles.row}>
            {options.icon ?? <SeedDot size={10} pulse />}
            <Text
              numberOfLines={1}
              style={[
                typography.titleSmall,
                { color: colors.onInverseSurface, fontFamily, flexShrink: 1 },
              ]}
            >
              {options.title}
            </Text>
            <View style={{ flex: 1 }} />
            {options.trailing}
          </View>
          {hasDetail ? (
            <Animated.View
              style={{
                opacity: expandAnim,
                marginTop: 6,
                transform: [
                  {
                    translateY: expandAnim.interpolate({
                      inputRange: [0, 1],
                      outputRange: [8, 0],
                    }),
                  },
                ],
              }}
            >
              {options.message ? (
                <Text
                  style={[
                    typography.bodyMedium,
                    { color: colors.onInverseSurface, fontFamily, opacity: 0.85 },
                  ]}
                >
                  {options.message}
                </Text>
              ) : null}
              {options.expandedContent}
            </Animated.View>
          ) : null}
        </Animated.View>
      </Pressable>
    </Animated.View>
  );
}

/**
 * Overlay host rendered automatically by SukoonProvider — you normally don't
 * render this yourself; call `useIsland().show({...})` from anywhere.
 */
export function SukoonIslandHost() {
  const { island, hideIsland } = useSukoonOverlay();
  const [rendered, setRendered] = useState<IslandState | null>(null);
  const [leaving, setLeaving] = useState(false);

  useEffect(() => {
    if (island) {
      setRendered(island);
      setLeaving(false);
    } else if (rendered) {
      setLeaving(true);
      const t = setTimeout(() => {
        setRendered(null);
        setLeaving(false);
      }, 220);
      return () => clearTimeout(t);
    }
    return undefined;
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [island]);

  const dismiss = useCallback(() => hideIsland(), [hideIsland]);
  if (!rendered) return null;
  return (
    <View style={styles.host} pointerEvents="box-none">
      <IslandPill
        key={rendered.id}
        options={rendered}
        leaving={leaving}
        onDismiss={dismiss}
      />
    </View>
  );
}

export interface IslandProps {
  /** Declarative visibility. Omit to drive purely via ref. */
  visible?: boolean;
  options?: IslandOptions;
  onDismiss?: () => void;
  /** Distance from the top of the screen. Default 12. */
  top?: number;
}

/**
 * Standalone Sukoon Island pill with an imperative ref API:
 *
 * ```tsx
 * const island = useRef<IslandHandle>(null);
 * <Island ref={island} />
 * island.current?.show({ title: 'تم الحفظ', message: '...' });
 * ```
 *
 * For app-wide use prefer `useIsland()` — SukoonProvider hosts the island.
 */
export const Island = forwardRef<IslandHandle, IslandProps>(function Island(
  { visible, options, onDismiss, top = 12 },
  ref,
) {
  const [local, setLocal] = useState<IslandOptions | null>(null);
  const [key, setKey] = useState(0);

  useImperativeHandle(ref, () => ({
    show: (opts) => {
      setLocal(opts);
      setKey((k) => k + 1);
    },
    hide: () => setLocal(null),
    expand: () => setLocal((o) => (o ? { ...o, expanded: true } : o)),
    collapse: () => setLocal((o) => (o ? { ...o, expanded: false } : o)),
  }));

  const active = visible === undefined ? local : visible ? (options ?? local) : null;
  if (!active) return null;
  return (
    <View style={[styles.host, { top }]} pointerEvents="box-none">
      <IslandPill
        key={key}
        options={active}
        leaving={false}
        onDismiss={() => {
          setLocal(null);
          onDismiss?.();
        }}
      />
    </View>
  );
});

const styles = StyleSheet.create({
  host: {
    position: 'absolute',
    top: 12,
    left: 0,
    right: 0,
    alignItems: 'center',
    zIndex: 1000,
    elevation: 10,
  },
  wrap: { alignItems: 'center' },
  pill: {
    paddingHorizontal: 18,
    paddingVertical: 13,
    overflow: 'hidden',
    justifyContent: 'flex-start',
  },
  row: { flexDirection: 'row', alignItems: 'center', gap: 10 },
});
