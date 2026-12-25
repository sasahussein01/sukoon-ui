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
import { type ViewStyle } from 'react-native';
import { type SukoonGlassMode, type SukoonGlassTone, type SukoonGlassWash, type SukoonIslandKind, type SukoonIslandStateName } from '../theme/tokens';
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
export declare function SukoonGlassSurface({ tone, mode, pill, reducedTransparency, renderBlur, style, testID, children, }: SukoonGlassSurfaceProps): React.JSX.Element;
export interface SukoonGlassBackdropProps {
    wash?: SukoonGlassWash;
    style?: ViewStyle;
    children?: ReactNode;
}
/** Quiet sage/ivory wash the glass floats over (token backdropWash). */
export declare function SukoonGlassBackdrop({ wash, style, children, }: SukoonGlassBackdropProps): React.JSX.Element;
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
export declare function SukoonGlassDock<T extends string = string>({ items, value, onChange, mode, seedTint, reducedTransparency, style, testID, }: SukoonGlassDockProps<T>): React.JSX.Element;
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
export declare function SukoonIslandV5({ kind, state, title, subtitle, value, meter, delta, deltaDirection, onAccept, onDecline, acceptLabel, declineLabel, splitTitle, onPress, style, testID, children, }: SukoonIslandV5Props): React.JSX.Element;
