/**
 * @sukoon/ui-react-native — Sukoon UI v23 for React Native.
 * Calm frosted glass v5 + black island v5, petal/gold-seed, no glow.
 * Arabic RTL first, 10 presets, Seed Bloom motion, zero native dependencies.
 */

// Theme
export { SukoonProvider, type SukoonProviderProps } from './theme/SukoonProvider';
export {
  useSukoonTheme,
  useIsland,
  useToast,
  type SukoonTheme,
  type IslandOptions,
  type ToastOptions,
  type ToastVariant,
} from './theme/context';
export {
  sukoonPresets,
  sukoonPresetList,
  sukoonSchemeFromSeed,
  blend,
  mix,
  type SukoonColors,
  type SukoonPreset,
  type SukoonPresetName,
  type SukoonColorSchemeName,
} from './theme/presets';
export {
  sukoonSpacing,
  sukoonRadius,
  sukoonTypography,
  sukoonMotion,
  sukoonShadow,
  sukoonBreakpoints,
  sukoonGlass,
  sukoonIsland,
  type SukoonTypeStyle,
  type SukoonGlassMode,
  type SukoonGlassTone,
  type SukoonGlassWash,
  type SukoonIslandKind,
  type SukoonIslandStateName,
} from './theme/tokens';
export { petalRadius, petalRadiusCustom, type PetalSize } from './theme/petal';

// Components
export { SeedDot, type SeedDotProps } from './components/SeedDot';
export {
  SukoonGlassSurface,
  SukoonGlassBackdrop,
  SukoonGlassDock,
  SukoonIslandV5,
  type SukoonGlassSurfaceProps,
  type SukoonGlassBackdropProps,
  type SukoonGlassDockItem,
  type SukoonGlassDockProps,
  type SukoonIslandV5Props,
} from './components/Glass';
export { Button, type ButtonProps, type ButtonVariant, type ButtonSize } from './components/Button';
export { Toggle, type ToggleProps } from './components/Toggle';
export { Slider, type SliderProps } from './components/Slider';
export { Card, type CardProps, type CardVariant } from './components/Card';
export { TextField, type TextFieldProps } from './components/TextField';
export { Chip, type ChipProps } from './components/Chip';
export {
  BottomNav,
  type BottomNavProps,
  type BottomNavItem,
} from './components/BottomNav';
export {
  Island,
  SukoonIslandHost,
  type IslandProps,
  type IslandHandle,
} from './components/Island';
export { Toast, SukoonToastHost, type ToastProps } from './components/Toast';
export { Dialog, type DialogProps } from './components/Dialog';
export { Sheet, type SheetProps } from './components/Sheet';
export { Rating, type RatingProps } from './components/Rating';
export {
  ProgressBar,
  ProgressRing,
  type ProgressBarProps,
  type ProgressRingProps,
} from './components/Progress';
export { Avatar, Badge, type AvatarProps, type BadgeProps } from './components/Avatar';
export {
  Segmented,
  type SegmentedProps,
  type SegmentedOption,
} from './components/Segmented';
export { SearchBar, type SearchBarProps } from './components/SearchBar';
export { OtpInput, type OtpInputProps } from './components/OtpInput';
export { Stepper, type StepperProps } from './components/Stepper';
export { SeedLoader, type SeedLoaderProps } from './components/SeedLoader';
export { SectionHeader, type SectionHeaderProps } from './components/SectionHeader';
export { SettingsRow, type SettingsRowProps } from './components/SettingsRow';

// Real brand-logo SVG data (v9.1, CC0 sources — render with react-native-svg's SvgXml)
export { BRAND_SVG, type BrandSvg } from './brand-svg-data';

// v22 — notification studio + smart center + multi live island.
// Honest note: RN core has no backdrop blur; glass = tint + hairline
// edge, with a renderBlur slot (e.g. expo-blur) for real frost.
export {
  SukoonNotificationStudio,
  SukoonSmartNotificationCenter,
  SukoonMultiLiveIsland,
  sukoonNotificationCode,
  groupSukoonNotifications,
  sukoonMorningSummary,
  sukoonMultiLivePriority,
  sortSukoonMultiLive,
  SUKOON_NOTIFICATION_CHANNELS,
  SUKOON_NOTIFICATION_KIND_LABEL_AR,
  SUKOON_IMPORTANCE_LABEL_AR,
  SUKOON_IMPORTANCE_WEIGHT,
  SUKOON_NOTIFICATION_DRAFT_DEFAULT,
  SUKOON_CODE_PLATFORM_LABEL,
  SUKOON_MULTI_LIVE_BASE,
  SUKOON_MULTI_LIVE_LABEL_AR,
  type SukoonNotificationKind,
  type SukoonNotificationImportance,
  type SukoonNotificationChannel,
  type SukoonNotificationDraft,
  type SukoonNotificationCodePlatform,
  type SukoonNotificationStudioProps,
  type SukoonSmartNotification,
  type SukoonChannelRule,
  type SukoonNotificationGroup,
  type SukoonMorningSummary,
  type SukoonSmartNotificationCenterProps,
  type SukoonMultiLiveKind,
  type SukoonMultiLiveActivity,
  type SukoonMultiLiveIslandProps,
} from './components/NotificationStudio';

// v23 — smart notification rules engine + morning digest + synced
// lyrics (LRC) + live-activity priority. Pure TypeScript, zero
// imports, same math as web `src/react/v23.ts` and Flutter v23.
export {
  evaluateSukoonSmartRules,
  partitionSukoonByDecision,
  sukoonDefaultSmartRules,
  sukoonMinuteInWindow,
  buildSukoonMorningDigest,
  parseSukoonLrc,
  sukoonActiveLyricIndex,
  sukoonLyricProgress,
  sukoonLyricWindow,
  sukoonLivePriorityV23,
  sortSukoonLiveActivitiesV23,
  sukoonPrimaryLiveActivityV23,
  SUKOON_RULE_IMPORTANCE_WEIGHT,
  SUKOON_DELIVERY_ACTION_LABEL_AR,
  SUKOON_SAMPLE_LRC_AR,
  SUKOON_LIVE_LABEL_AR_V23,
  SUKOON_LIVE_BASE_V23,
  type SukoonRuleImportance,
  type SukoonDeliveryAction,
  type SukoonIncomingNotification,
  type SukoonSmartRule,
  type SukoonRuleDecision,
  type SukoonDigestChannelCount,
  type SukoonMorningDigest,
  type SukoonMorningDigestOptions,
  type SukoonLyricLineV23,
  type SukoonParsedLyrics,
  type SukoonLyricLineState,
  type SukoonLyricWindowEntry,
  type SukoonLiveKindV23,
  type SukoonLiveActivityV23,
  type SukoonLiveSortOptions,
} from './v23';

// v24 — delivery-time prediction + evening summary + quick replies
// + skip learning + live share links. Pure TypeScript, zero imports.
export {
  sukoonEmptyChannelStats,
  sukoonRecordOpen,
  sukoonRecordDismiss,
  sukoonPredictBestWindow,
  sukoonDecideDeliveryTiming,
  sukoonBuildEveningSummary,
  sukoonRankQuickReplies,
  sukoonSkipPenalty,
  sukoonRerankBySkips,
  sukoonEncodeLiveShareLink,
  sukoonParseLiveShareLink,
  SUKOON_QUICK_REPLIES_AR,
  type SukoonChannelOpenStats,
  type SukoonDeliveryWindow,
  type SukoonDeliveryTiming,
  type SukoonDeliveryDecisionV24,
  type SukoonEveningSummaryInput,
  type SukoonEveningSummary,
  type SukoonQuickReplyStats,
  type SukoonSkipStats,
  type SukoonLiveKindV24,
  type SukoonLiveSharePayload,
} from './v24';
