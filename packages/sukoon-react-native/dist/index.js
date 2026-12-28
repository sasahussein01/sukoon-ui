"use strict";
/**
 * @sukoon/ui-react-native — Sukoon UI v23 for React Native.
 * Calm frosted glass v5 + black island v5, petal/gold-seed, no glow.
 * Arabic RTL first, 10 presets, Seed Bloom motion, zero native dependencies.
 */
Object.defineProperty(exports, "__esModule", { value: true });
exports.BRAND_SVG = exports.SettingsRow = exports.SectionHeader = exports.SeedLoader = exports.Stepper = exports.OtpInput = exports.SearchBar = exports.Segmented = exports.Badge = exports.Avatar = exports.ProgressRing = exports.ProgressBar = exports.Rating = exports.Sheet = exports.Dialog = exports.SukoonToastHost = exports.Toast = exports.SukoonIslandHost = exports.Island = exports.BottomNav = exports.Chip = exports.TextField = exports.Card = exports.Slider = exports.Toggle = exports.Button = exports.SukoonIslandV5 = exports.SukoonGlassDock = exports.SukoonGlassBackdrop = exports.SukoonGlassSurface = exports.SeedDot = exports.petalRadiusCustom = exports.petalRadius = exports.sukoonIsland = exports.sukoonGlass = exports.sukoonBreakpoints = exports.sukoonShadow = exports.sukoonMotion = exports.sukoonTypography = exports.sukoonRadius = exports.sukoonSpacing = exports.mix = exports.blend = exports.sukoonSchemeFromSeed = exports.sukoonPresetList = exports.sukoonPresets = exports.useToast = exports.useIsland = exports.useSukoonTheme = exports.SukoonProvider = void 0;
exports.SUKOON_QUICK_REPLIES_AR = exports.sukoonParseLiveShareLink = exports.sukoonEncodeLiveShareLink = exports.sukoonRerankBySkips = exports.sukoonSkipPenalty = exports.sukoonRankQuickReplies = exports.sukoonBuildEveningSummary = exports.sukoonDecideDeliveryTiming = exports.sukoonPredictBestWindow = exports.sukoonRecordDismiss = exports.sukoonRecordOpen = exports.sukoonEmptyChannelStats = exports.SUKOON_LIVE_BASE_V23 = exports.SUKOON_LIVE_LABEL_AR_V23 = exports.SUKOON_SAMPLE_LRC_AR = exports.SUKOON_DELIVERY_ACTION_LABEL_AR = exports.SUKOON_RULE_IMPORTANCE_WEIGHT = exports.sukoonPrimaryLiveActivityV23 = exports.sortSukoonLiveActivitiesV23 = exports.sukoonLivePriorityV23 = exports.sukoonLyricWindow = exports.sukoonLyricProgress = exports.sukoonActiveLyricIndex = exports.parseSukoonLrc = exports.buildSukoonMorningDigest = exports.sukoonMinuteInWindow = exports.sukoonDefaultSmartRules = exports.partitionSukoonByDecision = exports.evaluateSukoonSmartRules = exports.SUKOON_MULTI_LIVE_LABEL_AR = exports.SUKOON_MULTI_LIVE_BASE = exports.SUKOON_CODE_PLATFORM_LABEL = exports.SUKOON_NOTIFICATION_DRAFT_DEFAULT = exports.SUKOON_IMPORTANCE_WEIGHT = exports.SUKOON_IMPORTANCE_LABEL_AR = exports.SUKOON_NOTIFICATION_KIND_LABEL_AR = exports.SUKOON_NOTIFICATION_CHANNELS = exports.sortSukoonMultiLive = exports.sukoonMultiLivePriority = exports.sukoonMorningSummary = exports.groupSukoonNotifications = exports.sukoonNotificationCode = exports.SukoonMultiLiveIsland = exports.SukoonSmartNotificationCenter = exports.SukoonNotificationStudio = void 0;
// Theme
var SukoonProvider_1 = require("./theme/SukoonProvider");
Object.defineProperty(exports, "SukoonProvider", { enumerable: true, get: function () { return SukoonProvider_1.SukoonProvider; } });
var context_1 = require("./theme/context");
Object.defineProperty(exports, "useSukoonTheme", { enumerable: true, get: function () { return context_1.useSukoonTheme; } });
Object.defineProperty(exports, "useIsland", { enumerable: true, get: function () { return context_1.useIsland; } });
Object.defineProperty(exports, "useToast", { enumerable: true, get: function () { return context_1.useToast; } });
var presets_1 = require("./theme/presets");
Object.defineProperty(exports, "sukoonPresets", { enumerable: true, get: function () { return presets_1.sukoonPresets; } });
Object.defineProperty(exports, "sukoonPresetList", { enumerable: true, get: function () { return presets_1.sukoonPresetList; } });
Object.defineProperty(exports, "sukoonSchemeFromSeed", { enumerable: true, get: function () { return presets_1.sukoonSchemeFromSeed; } });
Object.defineProperty(exports, "blend", { enumerable: true, get: function () { return presets_1.blend; } });
Object.defineProperty(exports, "mix", { enumerable: true, get: function () { return presets_1.mix; } });
var tokens_1 = require("./theme/tokens");
Object.defineProperty(exports, "sukoonSpacing", { enumerable: true, get: function () { return tokens_1.sukoonSpacing; } });
Object.defineProperty(exports, "sukoonRadius", { enumerable: true, get: function () { return tokens_1.sukoonRadius; } });
Object.defineProperty(exports, "sukoonTypography", { enumerable: true, get: function () { return tokens_1.sukoonTypography; } });
Object.defineProperty(exports, "sukoonMotion", { enumerable: true, get: function () { return tokens_1.sukoonMotion; } });
Object.defineProperty(exports, "sukoonShadow", { enumerable: true, get: function () { return tokens_1.sukoonShadow; } });
Object.defineProperty(exports, "sukoonBreakpoints", { enumerable: true, get: function () { return tokens_1.sukoonBreakpoints; } });
Object.defineProperty(exports, "sukoonGlass", { enumerable: true, get: function () { return tokens_1.sukoonGlass; } });
Object.defineProperty(exports, "sukoonIsland", { enumerable: true, get: function () { return tokens_1.sukoonIsland; } });
var petal_1 = require("./theme/petal");
Object.defineProperty(exports, "petalRadius", { enumerable: true, get: function () { return petal_1.petalRadius; } });
Object.defineProperty(exports, "petalRadiusCustom", { enumerable: true, get: function () { return petal_1.petalRadiusCustom; } });
// Components
var SeedDot_1 = require("./components/SeedDot");
Object.defineProperty(exports, "SeedDot", { enumerable: true, get: function () { return SeedDot_1.SeedDot; } });
var Glass_1 = require("./components/Glass");
Object.defineProperty(exports, "SukoonGlassSurface", { enumerable: true, get: function () { return Glass_1.SukoonGlassSurface; } });
Object.defineProperty(exports, "SukoonGlassBackdrop", { enumerable: true, get: function () { return Glass_1.SukoonGlassBackdrop; } });
Object.defineProperty(exports, "SukoonGlassDock", { enumerable: true, get: function () { return Glass_1.SukoonGlassDock; } });
Object.defineProperty(exports, "SukoonIslandV5", { enumerable: true, get: function () { return Glass_1.SukoonIslandV5; } });
var Button_1 = require("./components/Button");
Object.defineProperty(exports, "Button", { enumerable: true, get: function () { return Button_1.Button; } });
var Toggle_1 = require("./components/Toggle");
Object.defineProperty(exports, "Toggle", { enumerable: true, get: function () { return Toggle_1.Toggle; } });
var Slider_1 = require("./components/Slider");
Object.defineProperty(exports, "Slider", { enumerable: true, get: function () { return Slider_1.Slider; } });
var Card_1 = require("./components/Card");
Object.defineProperty(exports, "Card", { enumerable: true, get: function () { return Card_1.Card; } });
var TextField_1 = require("./components/TextField");
Object.defineProperty(exports, "TextField", { enumerable: true, get: function () { return TextField_1.TextField; } });
var Chip_1 = require("./components/Chip");
Object.defineProperty(exports, "Chip", { enumerable: true, get: function () { return Chip_1.Chip; } });
var BottomNav_1 = require("./components/BottomNav");
Object.defineProperty(exports, "BottomNav", { enumerable: true, get: function () { return BottomNav_1.BottomNav; } });
var Island_1 = require("./components/Island");
Object.defineProperty(exports, "Island", { enumerable: true, get: function () { return Island_1.Island; } });
Object.defineProperty(exports, "SukoonIslandHost", { enumerable: true, get: function () { return Island_1.SukoonIslandHost; } });
var Toast_1 = require("./components/Toast");
Object.defineProperty(exports, "Toast", { enumerable: true, get: function () { return Toast_1.Toast; } });
Object.defineProperty(exports, "SukoonToastHost", { enumerable: true, get: function () { return Toast_1.SukoonToastHost; } });
var Dialog_1 = require("./components/Dialog");
Object.defineProperty(exports, "Dialog", { enumerable: true, get: function () { return Dialog_1.Dialog; } });
var Sheet_1 = require("./components/Sheet");
Object.defineProperty(exports, "Sheet", { enumerable: true, get: function () { return Sheet_1.Sheet; } });
var Rating_1 = require("./components/Rating");
Object.defineProperty(exports, "Rating", { enumerable: true, get: function () { return Rating_1.Rating; } });
var Progress_1 = require("./components/Progress");
Object.defineProperty(exports, "ProgressBar", { enumerable: true, get: function () { return Progress_1.ProgressBar; } });
Object.defineProperty(exports, "ProgressRing", { enumerable: true, get: function () { return Progress_1.ProgressRing; } });
var Avatar_1 = require("./components/Avatar");
Object.defineProperty(exports, "Avatar", { enumerable: true, get: function () { return Avatar_1.Avatar; } });
Object.defineProperty(exports, "Badge", { enumerable: true, get: function () { return Avatar_1.Badge; } });
var Segmented_1 = require("./components/Segmented");
Object.defineProperty(exports, "Segmented", { enumerable: true, get: function () { return Segmented_1.Segmented; } });
var SearchBar_1 = require("./components/SearchBar");
Object.defineProperty(exports, "SearchBar", { enumerable: true, get: function () { return SearchBar_1.SearchBar; } });
var OtpInput_1 = require("./components/OtpInput");
Object.defineProperty(exports, "OtpInput", { enumerable: true, get: function () { return OtpInput_1.OtpInput; } });
var Stepper_1 = require("./components/Stepper");
Object.defineProperty(exports, "Stepper", { enumerable: true, get: function () { return Stepper_1.Stepper; } });
var SeedLoader_1 = require("./components/SeedLoader");
Object.defineProperty(exports, "SeedLoader", { enumerable: true, get: function () { return SeedLoader_1.SeedLoader; } });
var SectionHeader_1 = require("./components/SectionHeader");
Object.defineProperty(exports, "SectionHeader", { enumerable: true, get: function () { return SectionHeader_1.SectionHeader; } });
var SettingsRow_1 = require("./components/SettingsRow");
Object.defineProperty(exports, "SettingsRow", { enumerable: true, get: function () { return SettingsRow_1.SettingsRow; } });
// Real brand-logo SVG data (v9.1, CC0 sources — render with react-native-svg's SvgXml)
var brand_svg_data_1 = require("./brand-svg-data");
Object.defineProperty(exports, "BRAND_SVG", { enumerable: true, get: function () { return brand_svg_data_1.BRAND_SVG; } });
// v22 — notification studio + smart center + multi live island.
// Honest note: RN core has no backdrop blur; glass = tint + hairline
// edge, with a renderBlur slot (e.g. expo-blur) for real frost.
var NotificationStudio_1 = require("./components/NotificationStudio");
Object.defineProperty(exports, "SukoonNotificationStudio", { enumerable: true, get: function () { return NotificationStudio_1.SukoonNotificationStudio; } });
Object.defineProperty(exports, "SukoonSmartNotificationCenter", { enumerable: true, get: function () { return NotificationStudio_1.SukoonSmartNotificationCenter; } });
Object.defineProperty(exports, "SukoonMultiLiveIsland", { enumerable: true, get: function () { return NotificationStudio_1.SukoonMultiLiveIsland; } });
Object.defineProperty(exports, "sukoonNotificationCode", { enumerable: true, get: function () { return NotificationStudio_1.sukoonNotificationCode; } });
Object.defineProperty(exports, "groupSukoonNotifications", { enumerable: true, get: function () { return NotificationStudio_1.groupSukoonNotifications; } });
Object.defineProperty(exports, "sukoonMorningSummary", { enumerable: true, get: function () { return NotificationStudio_1.sukoonMorningSummary; } });
Object.defineProperty(exports, "sukoonMultiLivePriority", { enumerable: true, get: function () { return NotificationStudio_1.sukoonMultiLivePriority; } });
Object.defineProperty(exports, "sortSukoonMultiLive", { enumerable: true, get: function () { return NotificationStudio_1.sortSukoonMultiLive; } });
Object.defineProperty(exports, "SUKOON_NOTIFICATION_CHANNELS", { enumerable: true, get: function () { return NotificationStudio_1.SUKOON_NOTIFICATION_CHANNELS; } });
Object.defineProperty(exports, "SUKOON_NOTIFICATION_KIND_LABEL_AR", { enumerable: true, get: function () { return NotificationStudio_1.SUKOON_NOTIFICATION_KIND_LABEL_AR; } });
Object.defineProperty(exports, "SUKOON_IMPORTANCE_LABEL_AR", { enumerable: true, get: function () { return NotificationStudio_1.SUKOON_IMPORTANCE_LABEL_AR; } });
Object.defineProperty(exports, "SUKOON_IMPORTANCE_WEIGHT", { enumerable: true, get: function () { return NotificationStudio_1.SUKOON_IMPORTANCE_WEIGHT; } });
Object.defineProperty(exports, "SUKOON_NOTIFICATION_DRAFT_DEFAULT", { enumerable: true, get: function () { return NotificationStudio_1.SUKOON_NOTIFICATION_DRAFT_DEFAULT; } });
Object.defineProperty(exports, "SUKOON_CODE_PLATFORM_LABEL", { enumerable: true, get: function () { return NotificationStudio_1.SUKOON_CODE_PLATFORM_LABEL; } });
Object.defineProperty(exports, "SUKOON_MULTI_LIVE_BASE", { enumerable: true, get: function () { return NotificationStudio_1.SUKOON_MULTI_LIVE_BASE; } });
Object.defineProperty(exports, "SUKOON_MULTI_LIVE_LABEL_AR", { enumerable: true, get: function () { return NotificationStudio_1.SUKOON_MULTI_LIVE_LABEL_AR; } });
// v23 — smart notification rules engine + morning digest + synced
// lyrics (LRC) + live-activity priority. Pure TypeScript, zero
// imports, same math as web `src/react/v23.ts` and Flutter v23.
var v23_1 = require("./v23");
Object.defineProperty(exports, "evaluateSukoonSmartRules", { enumerable: true, get: function () { return v23_1.evaluateSukoonSmartRules; } });
Object.defineProperty(exports, "partitionSukoonByDecision", { enumerable: true, get: function () { return v23_1.partitionSukoonByDecision; } });
Object.defineProperty(exports, "sukoonDefaultSmartRules", { enumerable: true, get: function () { return v23_1.sukoonDefaultSmartRules; } });
Object.defineProperty(exports, "sukoonMinuteInWindow", { enumerable: true, get: function () { return v23_1.sukoonMinuteInWindow; } });
Object.defineProperty(exports, "buildSukoonMorningDigest", { enumerable: true, get: function () { return v23_1.buildSukoonMorningDigest; } });
Object.defineProperty(exports, "parseSukoonLrc", { enumerable: true, get: function () { return v23_1.parseSukoonLrc; } });
Object.defineProperty(exports, "sukoonActiveLyricIndex", { enumerable: true, get: function () { return v23_1.sukoonActiveLyricIndex; } });
Object.defineProperty(exports, "sukoonLyricProgress", { enumerable: true, get: function () { return v23_1.sukoonLyricProgress; } });
Object.defineProperty(exports, "sukoonLyricWindow", { enumerable: true, get: function () { return v23_1.sukoonLyricWindow; } });
Object.defineProperty(exports, "sukoonLivePriorityV23", { enumerable: true, get: function () { return v23_1.sukoonLivePriorityV23; } });
Object.defineProperty(exports, "sortSukoonLiveActivitiesV23", { enumerable: true, get: function () { return v23_1.sortSukoonLiveActivitiesV23; } });
Object.defineProperty(exports, "sukoonPrimaryLiveActivityV23", { enumerable: true, get: function () { return v23_1.sukoonPrimaryLiveActivityV23; } });
Object.defineProperty(exports, "SUKOON_RULE_IMPORTANCE_WEIGHT", { enumerable: true, get: function () { return v23_1.SUKOON_RULE_IMPORTANCE_WEIGHT; } });
Object.defineProperty(exports, "SUKOON_DELIVERY_ACTION_LABEL_AR", { enumerable: true, get: function () { return v23_1.SUKOON_DELIVERY_ACTION_LABEL_AR; } });
Object.defineProperty(exports, "SUKOON_SAMPLE_LRC_AR", { enumerable: true, get: function () { return v23_1.SUKOON_SAMPLE_LRC_AR; } });
Object.defineProperty(exports, "SUKOON_LIVE_LABEL_AR_V23", { enumerable: true, get: function () { return v23_1.SUKOON_LIVE_LABEL_AR_V23; } });
Object.defineProperty(exports, "SUKOON_LIVE_BASE_V23", { enumerable: true, get: function () { return v23_1.SUKOON_LIVE_BASE_V23; } });
// v24 — delivery-time prediction + evening summary + quick replies
// + skip learning + live share links. Pure TypeScript, zero imports.
var v24_1 = require("./v24");
Object.defineProperty(exports, "sukoonEmptyChannelStats", { enumerable: true, get: function () { return v24_1.sukoonEmptyChannelStats; } });
Object.defineProperty(exports, "sukoonRecordOpen", { enumerable: true, get: function () { return v24_1.sukoonRecordOpen; } });
Object.defineProperty(exports, "sukoonRecordDismiss", { enumerable: true, get: function () { return v24_1.sukoonRecordDismiss; } });
Object.defineProperty(exports, "sukoonPredictBestWindow", { enumerable: true, get: function () { return v24_1.sukoonPredictBestWindow; } });
Object.defineProperty(exports, "sukoonDecideDeliveryTiming", { enumerable: true, get: function () { return v24_1.sukoonDecideDeliveryTiming; } });
Object.defineProperty(exports, "sukoonBuildEveningSummary", { enumerable: true, get: function () { return v24_1.sukoonBuildEveningSummary; } });
Object.defineProperty(exports, "sukoonRankQuickReplies", { enumerable: true, get: function () { return v24_1.sukoonRankQuickReplies; } });
Object.defineProperty(exports, "sukoonSkipPenalty", { enumerable: true, get: function () { return v24_1.sukoonSkipPenalty; } });
Object.defineProperty(exports, "sukoonRerankBySkips", { enumerable: true, get: function () { return v24_1.sukoonRerankBySkips; } });
Object.defineProperty(exports, "sukoonEncodeLiveShareLink", { enumerable: true, get: function () { return v24_1.sukoonEncodeLiveShareLink; } });
Object.defineProperty(exports, "sukoonParseLiveShareLink", { enumerable: true, get: function () { return v24_1.sukoonParseLiveShareLink; } });
Object.defineProperty(exports, "SUKOON_QUICK_REPLIES_AR", { enumerable: true, get: function () { return v24_1.SUKOON_QUICK_REPLIES_AR; } });
