import React from 'react';
import { type ToastOptions } from '../theme/context';
export type { ToastOptions, ToastVariant } from '../theme/context';
export { useToast } from '../theme/context';
/** Rendered automatically by SukoonProvider; use `useToast().show(...)`. */
export declare function SukoonToastHost(): React.JSX.Element | null;
export interface ToastProps extends ToastOptions {
    visible: boolean;
    onDismiss?: () => void;
    /** Distance from the bottom of the screen. Default 28. */
    bottom?: number;
}
/** Declarative toast pill (for app-wide use prefer `useToast()`). */
export declare function Toast({ visible, onDismiss, bottom, ...options }: ToastProps): React.JSX.Element | null;
