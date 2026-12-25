/**
 * Glass v5 + Island v5 (v16 parity) — calm frosted glass surface, backdrop
 * wash, seed dock and the black island pill, mirroring sukoon-tokens
 * `glass`/`island` and the web `.sk-glass-*` / `.sk-island5` classes.
 * Petal + gold seed, no glow.
 *
 * Honest RN note: React Native core has no backdrop blur, so the surface is
 * the translucent tint + hairline edge from the tokens. For real frost pass
 * `renderBlur={(intensity) => <BlurView intensity={intensity} ... />}`
 * (e.g. expo-blur) — it is rendered behind the content with the token blur
 * tier for the chosen tone. Zero native dependencies either way.
 */
import React, { type ReactNode } from 'react';
import {
  Pressable,
  StyleSheet,
  Text,
  View,
  type ViewStyle,
} from 'react-native';
import { useSukoonTheme } from '../theme/context';
import { petalRadiusCustom } from '../theme/petal';
import {
  sukoonGlass,
  sukoonIsland,
  sukoonShadow,
  type SukoonGlassMode,
  type SukoonGlassTone,
  type SukoonGlassWash,
  type SukoonIslandKind,
  type SukoonIslandStateName,
} from '../theme/tokens';
import { SeedDot } from './SeedDot';

function glassPalette(isDark: boolean, mode?: SukoonGlassMode) {
  return sukoonGlass.colors[mode ?? (isDark ? 'dark' : 'light')];
}

/* ---------------------------------------------------------- Glass surface */
export interface SukoonGlassSurfaceProps {
  /** default · strong (sheet/dialog) · soft · light (light-glass tier) ·
   *  seed / seed-strong (seed-tinted glass) */
  tone?: SukoonGlassTone;
  mode?: SukoonGlassMode;
  /** Pill radius instead of the glass petal (30/12). */
  pill?: boolean;
  /** Reduced-transparency fallback: solid token tint, no translucency. */
  reducedTransparency?: boolean;
  /** Optional real-blur slot; receives the token blur tier intensity. */
  renderBlur?: (intensity: number) => ReactNode;
  style?: ViewStyle;
  testID?: string;
  children?: ReactNode;
}

export function SukoonGlassSurface({
  tone = 'default',
  mode,
  pill = false,
  reducedTransparency = false,
  renderBlur,
  style,
  testID,
  children,
}: SukoonGlassSurfaceProps) {
  const { isDark, isRTL, colors } = useSukoonTheme();
  const g = glassPalette(isDark, mode);
  const seedTint = isDark ? sukoonGlass.seedTint.dark : sukoonGlass.seedTint.light;
  const seedTintStrong = isDark
    ? sukoonGlass.seedTint.darkStrong
    : sukoonGlass.seedTint.lightStrong;
  const backgroundColor = reducedTransparency
    ? tone === 'soft' || tone === 'light'
      ? g.solidSoft
      : g.solid
    : tone === 'strong' || tone === 'seed-strong'
      ? g.tintStrong
      : tone === 'soft' || tone === 'light'
        ? g.tintSoft
        : g.tint;
  const blurIntensity =
    tone === 'light'
      ? sukoonGlass.blur.light
      : tone === 'strong' || tone === 'seed-strong'
        ? sukoonGlass.blur.strong
        : sukoonGlass.blur.standard;
  return (
    <View
      testID={testID}
      style={[
        styles.surface,
        pill
          ? { borderRadius: 999 }
          : petalRadiusCustom(sukoonGlass.petal.large, sukoonGlass.petal.seed, isRTL),
        sukoonShadow(tone === 'soft' || tone === 'light' ? 'card' : 'raised', colors.shadow),
        { backgroundColor, borderColor: g.edge },
        style,
      ]}
    >
      {renderBlur && !reducedTransparency ? (
        <View style={StyleSheet.absoluteFill} pointerEvents="none">
          {renderBlur(blurIntensity)}
        </View>
      ) : null}
      {tone === 'seed' || tone === 'seed-strong' ? (
        <View
          pointerEvents="none"
          style={[
            StyleSheet.absoluteFill,
            { backgroundColor: tone === 'seed' ? seedTint : seedTintStrong },
          ]}
        />
      ) : null}
      {children}
    </View>
  );
}

/* --------------------------------------------------------- Backdrop wash */
export interface SukoonGlassBackdropProps {
  wash?: SukoonGlassWash;
  style?: ViewStyle;
  children?: ReactNode;
}

/** Quiet sage/ivory wash the glass floats over (token backdropWash). */
export function SukoonGlassBackdrop({
  wash = 'ivory',
  style,
  children,
}: SukoonGlassBackdropProps) {
  const w = sukoonGlass.backdropWash[wash];
  return (
    <View style={[{ flex: 1, backgroundColor: w.mid, overflow: 'hidden' }, style]}>
      <View
        pointerEvents="none"
        style={[styles.washSage, { backgroundColor: w.sageWash }]}
      />
      <View
        pointerEvents="none"
        style={[styles.washSand, { backgroundColor: w.sandWash }]}
      />
      {children}
    </View>
  );
}

/* ------------------------------------------------------------------- Dock */
export interface SukoonGlassDockItem<T extends string = string> {
  value: T;
  label: string;
  icon?: ReactNode;
}

export interface SukoonGlassDockProps<T extends string = string> {
  items: SukoonGlassDockItem<T>[];
  value: T;
  onChange: (value: T) => void;
  mode?: SukoonGlassMode;
  /** Gold seed dot under the active item. Default true. */
  seedTint?: boolean;
  reducedTransparency?: boolean;
  style?: ViewStyle;
  testID?: string;
}

/** Floating glass dock: active item is the olive pill + gold seed dot. */
export function SukoonGlassDock<T extends string = string>({
  items,
  value,
  onChange,
  mode,
  seedTint = true,
  reducedTransparency = false,
  style,
  testID,
}: SukoonGlassDockProps<T>) {
  const { isDark, fontFamily, colors } = useSukoonTheme();
  const g = glassPalette(isDark, mode);
  return (
    <View
      testID={testID}
      accessibilityRole="tablist"
      style={[
        styles.dock,
        sukoonShadow('floating', colors.shadow),
        {
          backgroundColor: reducedTransparency ? g.solid : g.tint,
          borderColor: g.edge,
        },
        style,
      ]}
    >
      {items.map((item) => {
        const active = item.value === value;
        return (
          <Pressable
            key={item.value}
            accessibilityRole="tab"
            accessibilityLabel={item.label}
            accessibilityState={{ selected: active }}
            onPress={() => onChange(item.value)}
            style={[
              styles.dockItem,
              active ? { backgroundColor: g.olive } : null,
            ]}
          >
            {item.icon}
            <Text
              style={{
                color: active ? '#F7F5EC' : g.inkSoft,
                fontFamily,
                fontSize: 11.5,
                fontWeight: '600',
              }}
            >
              {item.label}
            </Text>
            {seedTint && active ? (
              <View style={[styles.dockSeed, { backgroundColor: g.seed }]} />
            ) : null}
          </Pressable>
        );
      })}
    </View>
  );
}

/* -------------------------------------------------------------- Island v5 */
export interface SukoonIslandV5Props {
  kind: SukoonIslandKind;
  state?: SukoonIslandStateName;
  title?: string;
  subtitle?: string;
  /** Trailing value: timer, %, score, price… */
  value?: string;
  /** 0..100 meter (charging / share / timer progress). */
  meter?: number;
  delta?: string;
  deltaDirection?: 'up' | 'down';
  onAccept?: () => void;
  onDecline?: () => void;
  acceptLabel?: string;
  declineLabel?: string;
  /** Second mini-pill title for the split state. */
  splitTitle?: string;
  onPress?: () => void;
  style?: ViewStyle;
  testID?: string;
  children?: ReactNode;
}

/** Island v5: one black pill, ten live kinds, compact/expanded/split. */
export function SukoonIslandV5({
  kind,
  state = 'compact',
  title,
  subtitle,
  value,
  meter,
  delta,
  deltaDirection = 'up',
  onAccept,
  onDecline,
  acceptLabel = 'قبول',
  declineLabel = 'رفض',
  splitTitle,
  onPress,
  style,
  testID,
  children,
}: SukoonIslandV5Props) {
  const { fontFamily, isRTL, colors } = useSukoonTheme();
  const c = sukoonIsland.colors;
  const sz = sukoonIsland.sizes;
  const expanded = state === 'expanded';
  const meterValue =
    meter == null ? null : Math.min(100, Math.max(0, meter));

  const leading =
    kind === 'recording' ? (
      <View style={[styles.recDot, { backgroundColor: c.danger }]} />
    ) : kind === 'face-unlock' ? (
      <View style={[styles.check, { backgroundColor: sukoonGlass.colors.light.olive }]}>
        <Text style={{ color: '#F4F2E9', fontWeight: '800' }}>✓</Text>
      </View>
    ) : kind === 'navigation' ? (
      <Text
        style={{
          color: c.ok,
          fontSize: 20,
          transform: isRTL ? [{ scaleX: -1 }] : undefined,
        }}
      >
        ➤
      </Text>
    ) : (
      <SeedDot size={9} color={sukoonGlass.colors.light.seed} />
    );

  const trailing =
    kind === 'call' && (onAccept || onDecline) ? (
      <View style={styles.row}>
        {onDecline ? (
          <Pressable
            accessibilityRole="button"
            accessibilityLabel={declineLabel}
            onPress={onDecline}
            style={[styles.action, { backgroundColor: c.decline }]}
          >
            <Text style={{ color: c.ink }}>✕</Text>
          </Pressable>
        ) : null}
        {onAccept ? (
          <Pressable
            accessibilityRole="button"
            accessibilityLabel={acceptLabel}
            onPress={onAccept}
            style={[styles.action, { backgroundColor: c.accept }]}
          >
            <Text style={{ color: c.ink }}>✓</Text>
          </Pressable>
        ) : null}
      </View>
    ) : delta != null ? (
      <Text
        style={{
          color: deltaDirection === 'up' ? c.ok : c.danger,
          fontFamily,
          fontWeight: '700',
        }}
      >
        {delta}
      </Text>
    ) : value != null ? (
      <Text style={{ color: c.ink, fontFamily, fontWeight: '700' }}>{value}</Text>
    ) : null;

  const pill = (
    <Pressable
      testID={testID}
      accessibilityRole={onPress ? 'button' : undefined}
      accessibilityLabel={[title, subtitle, value].filter(Boolean).join('، ')}
      accessibilityState={onPress ? { expanded } : undefined}
      onPress={onPress}
      style={[
        styles.island,
        sukoonShadow('floating', colors.shadow),
        expanded
          ? {
              width: sz.expandedWidth,
              maxWidth: '100%',
              paddingHorizontal: sz.expandedPaddingInline,
              paddingVertical: sz.expandedPaddingBlock,
              ...petalRadiusCustom(sz.petalLarge, sz.petalSeed, isRTL),
            }
          : {
              minHeight: state === 'split' ? sz.splitMinHeight : sz.compactMinHeight,
              paddingHorizontal: sz.compactPaddingInline,
              paddingVertical: sz.compactPaddingBlock,
              borderRadius: 999,
            },
        { backgroundColor: c.background, borderColor: c.edge },
        style,
      ]}
    >
      <View style={styles.row}>
        {leading}
        <View style={{ flexShrink: 1 }}>
          {title ? (
            <Text
              numberOfLines={1}
              style={{ color: c.ink, fontFamily, fontWeight: '600' }}
            >
              {title}
            </Text>
          ) : null}
          {subtitle ? (
            <Text numberOfLines={1} style={{ color: c.sub, fontFamily, fontSize: 13 }}>
              {subtitle}
            </Text>
          ) : null}
        </View>
        <View style={{ flex: 1 }} />
        {trailing}
      </View>
      {meterValue != null ? (
        <View style={[styles.meter, { backgroundColor: c.meterTrack }]}>
          <View
            accessibilityRole="progressbar"
            accessibilityValue={{ min: 0, max: 100, now: Math.round(meterValue) }}
            style={{
              height: '100%',
              width: `${meterValue}%`,
              borderRadius: 3,
              backgroundColor:
                kind === 'charging'
                  ? c.ok
                  : kind === 'share'
                    ? c.shareMeter
                    : sukoonGlass.colors.light.seed,
            }}
          />
        </View>
      ) : null}
      {expanded ? children : null}
    </Pressable>
  );

  if (state === 'split') {
    return (
      <View style={[styles.row, { gap: sz.splitGap, alignSelf: 'center' }]}>
        {pill}
        <View
          style={[
            styles.island,
            styles.row,
            {
              minHeight: sz.splitMinHeight,
              paddingHorizontal: 16,
              paddingVertical: 7,
              borderRadius: 999,
              backgroundColor: c.background,
              borderColor: c.edge,
            },
          ]}
        >
          <SeedDot size={9} color={sukoonGlass.colors.light.seed} />
          <Text style={{ color: c.ink, fontFamily, fontWeight: '600' }}>
            {splitTitle}
          </Text>
        </View>
      </View>
    );
  }
  return pill;
}

const styles = StyleSheet.create({
  surface: {
    borderWidth: 1,
    padding: 22,
    overflow: 'hidden',
  },
  washSage: {
    position: 'absolute',
    top: -160,
    end: -80,
    width: 360,
    height: 360,
    borderRadius: 180,
  },
  washSand: {
    position: 'absolute',
    bottom: -180,
    start: -90,
    width: 380,
    height: 380,
    borderRadius: 190,
  },
  dock: {
    flexDirection: 'row',
    alignSelf: 'center',
    gap: 4,
    padding: 6,
    borderRadius: 999,
    borderWidth: 1,
  },
  dockItem: {
    alignItems: 'center',
    justifyContent: 'center',
    gap: 2,
    minHeight: 52,
    paddingHorizontal: 18,
    paddingVertical: 8,
    borderRadius: 999,
  },
  dockSeed: {
    width: 6,
    height: 6,
    borderRadius: 3,
    marginTop: 2,
  },
  island: {
    alignSelf: 'center',
    borderWidth: 1,
    gap: 10,
    maxWidth: sukoonIsland.sizes.maxWidth,
  },
  row: { flexDirection: 'row', alignItems: 'center', gap: 12 },
  action: {
    width: sukoonIsland.sizes.action,
    height: sukoonIsland.sizes.action,
    borderRadius: 999,
    alignItems: 'center',
    justifyContent: 'center',
  },
  meter: {
    height: sukoonIsland.sizes.meterHeight,
    borderRadius: 3,
    overflow: 'hidden',
  },
  recDot: {
    width: sukoonIsland.sizes.recDot,
    height: sukoonIsland.sizes.recDot,
    borderRadius: 999,
  },
  check: {
    width: sukoonIsland.sizes.check,
    height: sukoonIsland.sizes.check,
    borderRadius: 999,
    alignItems: 'center',
    justifyContent: 'center',
  },
});
