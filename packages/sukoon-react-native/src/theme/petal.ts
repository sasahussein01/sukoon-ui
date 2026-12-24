/**
 * The signature Sukoon petal corner: three generous corners and one small
 * "seed" corner at the bottom-start. In RTL the seed corner mirrors to the
 * bottom-right, exactly like Flutter's `BorderRadiusDirectional` petal.
 */
import { I18nManager, type ViewStyle } from 'react-native';
import { sukoonRadius } from './tokens';

export type PetalSize = 'small' | 'medium' | 'large';

const PETAL: Record<PetalSize, { large: number; small: number }> = {
  // petalSmall: 20/20/20/8
  small: { large: sukoonRadius.md, small: 8 },
  // petal: 28/28/28/10
  medium: { large: sukoonRadius.lg, small: sukoonRadius.xs },
  // petalLarge: 36/36/36/14
  large: { large: sukoonRadius.xl, small: sukoonRadius.sm },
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
export function petalRadius(
  size: PetalSize = 'medium',
  isRTL: boolean = I18nManager.isRTL,
): Pick<
  ViewStyle,
  | 'borderTopLeftRadius'
  | 'borderTopRightRadius'
  | 'borderBottomLeftRadius'
  | 'borderBottomRightRadius'
> {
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
export function petalRadiusCustom(
  large: number,
  small: number,
  isRTL: boolean = I18nManager.isRTL,
): ReturnType<typeof petalRadius> {
  return {
    borderTopLeftRadius: large,
    borderTopRightRadius: large,
    borderBottomLeftRadius: isRTL ? large : small,
    borderBottomRightRadius: isRTL ? small : large,
  };
}
