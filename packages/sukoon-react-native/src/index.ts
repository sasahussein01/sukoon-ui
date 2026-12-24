/**
 * @sukoon/ui-react-native — Sukoon UI for React Native.
 * Calm, professional, Arabic RTL first. Petal corners, golden seed dot,
 * 10 presets, Seed Bloom motion, zero native dependencies.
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
  type SukoonTypeStyle,
} from './theme/tokens';
export { petalRadius, petalRadiusCustom, type PetalSize } from './theme/petal';

// Components
export { SeedDot, type SeedDotProps } from './components/SeedDot';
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
