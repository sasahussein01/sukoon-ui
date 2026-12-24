"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.SukoonContext = void 0;
exports.useSukoonTheme = useSukoonTheme;
exports.useIsland = useIsland;
exports.useToast = useToast;
exports.useSukoonOverlay = useSukoonOverlay;
const react_1 = require("react");
exports.SukoonContext = (0, react_1.createContext)(null);
function useSukoonContext(hook) {
    const ctx = (0, react_1.useContext)(exports.SukoonContext);
    if (!ctx) {
        throw new Error(`${hook} must be used inside <SukoonProvider>. Wrap your app root with it.`);
    }
    return ctx;
}
/** The active Sukoon theme: colors, preset, scheme, tokens. */
function useSukoonTheme() {
    return useSukoonContext('useSukoonTheme').theme;
}
/** Imperative Sukoon Island: `const island = useIsland(); island.show({...})`. */
function useIsland() {
    const ctx = useSukoonContext('useIsland');
    return { show: ctx.showIsland, hide: ctx.hideIsland };
}
/** Imperative toast: `const toast = useToast(); toast.show({ message })`. */
function useToast() {
    const ctx = useSukoonContext('useToast');
    return { show: ctx.showToast, hide: ctx.hideToast };
}
/** Internal: full context for the overlay hosts. */
function useSukoonOverlay() {
    return useSukoonContext('useSukoonOverlay');
}
