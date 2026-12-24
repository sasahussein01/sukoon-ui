import React, { type ReactNode } from 'react';
export interface DialogProps {
    visible: boolean;
    title: string;
    message?: string;
    children?: ReactNode;
    confirmLabel?: string;
    cancelLabel?: string;
    destructive?: boolean;
    onConfirm?: () => void;
    onCancel?: () => void;
    /** Tap outside to dismiss. Default true. */
    dismissible?: boolean;
    testID?: string;
}
/** Petal dialog with Seed Bloom entrance (contract → bloom → settle). */
export declare function Dialog({ visible, title, message, children, confirmLabel, cancelLabel, destructive, onConfirm, onCancel, dismissible, testID, }: DialogProps): React.JSX.Element;
