/**
 * Sukoon v22 RN parity — notification studio + smart notification
 * center + multi live island. Calm frosted glass, black island,
 * petal/gold seed, Arabic RTL, NO glow. Same model, labels, code
 * generation, grouping and learned-priority math as web `v22.tsx`.
 *
 * Honest RN note: React Native core has no backdrop blur, so the
 * glass here is the translucent tint + hairline edge from the tokens
 * (via SukoonGlassSurface). Pass `renderBlur` (e.g. expo-blur's
 * BlurView) for real frost — zero native dependencies either way.
 * Code generation is text only: it does not request notification
 * permission or schedule anything; wire the pasted code into your
 * own notifications setup (expo-notifications / Notifee / native).
 */
import React, { type ReactNode } from 'react';
import { type ViewStyle } from 'react-native';
export type SukoonNotificationKind = 'message' | 'call' | 'media' | 'delivery' | 'workout' | 'reminder' | 'system';
export type SukoonNotificationImportance = 'low' | 'default' | 'high' | 'urgent';
export interface SukoonNotificationChannel {
    id: string;
    labelAr: string;
}
export interface SukoonNotificationDraft {
    title: string;
    body: string;
    channelId: string;
    importance: SukoonNotificationImportance;
    kind: SukoonNotificationKind;
}
export declare const SUKOON_NOTIFICATION_CHANNELS: SukoonNotificationChannel[];
export declare const SUKOON_NOTIFICATION_KIND_LABEL_AR: Record<SukoonNotificationKind, string>;
export declare const SUKOON_IMPORTANCE_LABEL_AR: Record<SukoonNotificationImportance, string>;
export declare const SUKOON_IMPORTANCE_WEIGHT: Record<SukoonNotificationImportance, number>;
export declare const SUKOON_NOTIFICATION_DRAFT_DEFAULT: SukoonNotificationDraft;
export type SukoonNotificationCodePlatform = 'flutter' | 'kotlin' | 'swift' | 'web';
export declare const SUKOON_CODE_PLATFORM_LABEL: Record<SukoonNotificationCodePlatform, string>;
/** Generated, ready-to-paste notification code for one draft. */
export declare function sukoonNotificationCode(draft: SukoonNotificationDraft, platform: SukoonNotificationCodePlatform): string;
type RenderBlur = (intensity: number) => ReactNode;
export interface SukoonNotificationStudioProps {
    value?: SukoonNotificationDraft;
    initial?: SukoonNotificationDraft;
    onChange?: (draft: SukoonNotificationDraft) => void;
    channels?: SukoonNotificationChannel[];
    /** Optional real-blur slot forwarded to the glass surface. */
    renderBlur?: RenderBlur;
    style?: ViewStyle;
    testID?: string;
}
export declare function SukoonNotificationStudio({ value, initial, onChange, channels, renderBlur, style, testID, }: SukoonNotificationStudioProps): React.JSX.Element;
export interface SukoonSmartNotification {
    id: string;
    title: string;
    body?: string;
    channelId: string;
    kind: SukoonNotificationKind;
    importance: SukoonNotificationImportance;
    atLabel?: string;
    read?: boolean;
}
export interface SukoonChannelRule {
    channelId: string;
    labelAr: string;
    quiet: boolean;
    digest: boolean;
}
export interface SukoonNotificationGroup {
    channelId: string;
    labelAr: string;
    items: SukoonSmartNotification[];
    unread: number;
    topImportance: SukoonNotificationImportance;
}
export declare function groupSukoonNotifications(items: SukoonSmartNotification[], channels?: SukoonNotificationChannel[]): SukoonNotificationGroup[];
export interface SukoonMorningSummary {
    total: number;
    unread: number;
    urgent: number;
    heldForDigest: number;
    quieted: number;
    headlineAr: string;
}
export declare function sukoonMorningSummary(items: SukoonSmartNotification[], rules?: SukoonChannelRule[]): SukoonMorningSummary;
export interface SukoonSmartNotificationCenterProps {
    items: SukoonSmartNotification[];
    channels?: SukoonNotificationChannel[];
    rules?: SukoonChannelRule[];
    initialRules?: SukoonChannelRule[];
    onRuleChange?: (rules: SukoonChannelRule[]) => void;
    onOpenItem?: (item: SukoonSmartNotification) => void;
    renderBlur?: RenderBlur;
    style?: ViewStyle;
    testID?: string;
}
export declare function SukoonSmartNotificationCenter({ items, channels, rules, initialRules, onRuleChange, onOpenItem, renderBlur, style, testID, }: SukoonSmartNotificationCenterProps): React.JSX.Element;
export type SukoonMultiLiveKind = 'media' | 'call' | 'delivery' | 'workout';
export interface SukoonMultiLiveActivity {
    id: string;
    kind: SukoonMultiLiveKind;
    title: string;
    detail?: string;
    progress?: number;
    learnedScore?: number;
}
export declare const SUKOON_MULTI_LIVE_BASE: Record<SukoonMultiLiveKind, number>;
export declare const SUKOON_MULTI_LIVE_LABEL_AR: Record<SukoonMultiLiveKind, string>;
export declare function sukoonMultiLivePriority(activity: SukoonMultiLiveActivity, boost?: number): number;
export declare function sortSukoonMultiLive(activities: SukoonMultiLiveActivity[], boosts?: Record<string, number>): SukoonMultiLiveActivity[];
export interface SukoonMultiLiveIslandProps {
    activities: SukoonMultiLiveActivity[];
    onSelect?: (activity: SukoonMultiLiveActivity) => void;
    style?: ViewStyle;
    testID?: string;
}
export declare function SukoonMultiLiveIsland({ activities, onSelect, style, testID, }: SukoonMultiLiveIslandProps): React.JSX.Element | null;
export {};
