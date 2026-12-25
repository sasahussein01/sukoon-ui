"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.SukoonProvider = SukoonProvider;
const jsx_runtime_1 = require("react/jsx-runtime");
const react_1 = require("react");
const react_native_1 = require("react-native");
const Island_1 = require("../components/Island");
const Toast_1 = require("../components/Toast");
const context_1 = require("./context");
const presets_1 = require("./presets");
const tokens_1 = require("./tokens");
/**
 * Root provider: theme + Island/Toast overlay hosts.
 *
 * ```tsx
 * <SukoonProvider preset="sukoon" colorScheme="system">
 *   <App />
 * </SukoonProvider>
 * ```
 */
function SukoonProvider({ preset = 'sukoon', colorScheme = 'system', fontFamily, overlayHosts = true, children, }) {
    const systemScheme = (0, react_native_1.useColorScheme)();
    const scheme = colorScheme === 'system' ? (systemScheme === 'dark' ? 'dark' : 'light') : colorScheme;
    const [island, setIsland] = (0, react_1.useState)(null);
    const [toast, setToast] = (0, react_1.useState)(null);
    const idRef = (0, react_1.useRef)(0);
    const showIsland = (0, react_1.useCallback)((options) => {
        const id = ++idRef.current;
        setIsland({ ...options, id });
        return id;
    }, []);
    const hideIsland = (0, react_1.useCallback)(() => setIsland(null), []);
    const showToast = (0, react_1.useCallback)((options) => {
        const id = ++idRef.current;
        setToast({ ...options, id });
        return id;
    }, []);
    const hideToast = (0, react_1.useCallback)(() => setToast(null), []);
    const value = (0, react_1.useMemo)(() => {
        const presetObj = presets_1.sukoonPresets[preset];
        const theme = {
            presetName: preset,
            preset: presetObj,
            scheme,
            isDark: scheme === 'dark',
            colors: presetObj[scheme],
            isRTL: react_native_1.I18nManager.isRTL,
            fontFamily,
            spacing: tokens_1.sukoonSpacing,
            radius: tokens_1.sukoonRadius,
            typography: tokens_1.sukoonTypography,
            motion: tokens_1.sukoonMotion,
            glass: tokens_1.sukoonGlass,
            island: tokens_1.sukoonIsland,
        };
        return { theme, island, toast, showIsland, hideIsland, showToast, hideToast };
    }, [preset, scheme, fontFamily, island, toast, showIsland, hideIsland, showToast, hideToast]);
    return ((0, jsx_runtime_1.jsxs)(context_1.SukoonContext.Provider, { value: value, children: [children, overlayHosts ? ((0, jsx_runtime_1.jsxs)(jsx_runtime_1.Fragment, { children: [(0, jsx_runtime_1.jsx)(Island_1.SukoonIslandHost, {}), (0, jsx_runtime_1.jsx)(Toast_1.SukoonToastHost, {})] })) : null] }));
}
