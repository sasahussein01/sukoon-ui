"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.petalRadius = petalRadius;
exports.petalRadiusCustom = petalRadiusCustom;
/**
 * The signature Sukoon petal corner: three generous corners and one small
 * "seed" corner at the bottom-start. In RTL the seed corner mirrors to the
 * bottom-right, exactly like Flutter's `BorderRadiusDirectional` petal.
 */
const react_native_1 = require("react-native");
const tokens_1 = require("./tokens");
const PETAL = {
    // petalSmall: 20/20/20/8
    small: { large: tokens_1.sukoonRadius.md, small: 8 },
    // petal: 28/28/28/10
    medium: { large: tokens_1.sukoonRadius.lg, small: tokens_1.sukoonRadius.xs },
    // petalLarge: 36/36/36/14
    large: { large: tokens_1.sukoonRadius.xl, small: tokens_1.sukoonRadius.sm },
};
/**
 * RTL-aware petal border radii.
 *
 * @param size  'small' (20/8) | 'medium' (28/10, default) | 'large' (36/14)
 * @param isRTL defaults to `I18nManager.isRTL`; pass explicitly when you
 *              render a subtree in the opposite direction.
 *
 * ```tsx
 * <View style={[{ backgroundColor: colors.surfaceContainerLow }, petalRadius()]} />
 * ```
 */
function petalRadius(size = 'medium', isRTL = react_native_1.I18nManager.isRTL) {
    const { large, small } = PETAL[size];
    return {
        borderTopLeftRadius: large,
        borderTopRightRadius: large,
        // Seed corner = bottom-start: bottom-left in LTR, bottom-right in RTL.
        borderBottomLeftRadius: isRTL ? large : small,
        borderBottomRightRadius: isRTL ? small : large,
    };
}
/** Petal radii with custom corner values (large corners + seed corner). */
function petalRadiusCustom(large, small, isRTL = react_native_1.I18nManager.isRTL) {
    return {
        borderTopLeftRadius: large,
        borderTopRightRadius: large,
        borderBottomLeftRadius: isRTL ? large : small,
        borderBottomRightRadius: isRTL ? small : large,
    };
}
