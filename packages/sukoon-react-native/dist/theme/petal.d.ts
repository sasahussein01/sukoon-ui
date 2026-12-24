/**
 * The signature Sukoon petal corner: three generous corners and one small
 * "seed" corner at the bottom-start. In RTL the seed corner mirrors to the
 * bottom-right, exactly like Flutter's `BorderRadiusDirectional` petal.
 */
import { type ViewStyle } from 'react-native';
export type PetalSize = 'small' | 'medium' | 'large';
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
export declare function petalRadius(size?: PetalSize, isRTL?: boolean): Pick<ViewStyle, 'borderTopLeftRadius' | 'borderTopRightRadius' | 'borderBottomLeftRadius' | 'borderBottomRightRadius'>;
/** Petal radii with custom corner values (large corners + seed corner). */
export declare function petalRadiusCustom(large: number, small: number, isRTL?: boolean): ReturnType<typeof petalRadius>;
