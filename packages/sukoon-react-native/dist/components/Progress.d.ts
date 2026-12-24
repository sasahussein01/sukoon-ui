import React, { type ReactNode } from 'react';
import { type ViewStyle } from 'react-native';
export interface ProgressBarProps {
    /** 0..1 */
    progress: number;
    height?: number;
    color?: string;
    /** Golden seed dot riding the fill edge. Default true. */
    seedTip?: boolean;
    style?: ViewStyle;
    accessibilityLabel?: string;
    testID?: string;
}
/** Calm progress bar; fill grows from the start side (right in RTL). */
export declare function ProgressBar({ progress, height, color, seedTip, style, accessibilityLabel, testID, }: ProgressBarProps): React.JSX.Element;
export interface ProgressRingProps {
    /** 0..1 */
    progress: number;
    size?: number;
    strokeWidth?: number;
    color?: string;
    /** Center content; defaults to the percentage. */
    children?: ReactNode;
    style?: ViewStyle;
    accessibilityLabel?: string;
    testID?: string;
}
/**
 * Progress ring without SVG: 60 small rounded segments arranged by
 * rotate/translate transforms — smooth arc, zero dependencies.
 */
export declare function ProgressRing({ progress, size, strokeWidth, color, children, style, accessibilityLabel, testID, }: ProgressRingProps): React.JSX.Element;
