import React, { type ReactNode } from 'react';
export interface SheetProps {
    visible: boolean;
    onClose: () => void;
    title?: string;
    children: ReactNode;
    /** Fraction of screen height cap. Default 0.85. */
    maxHeightRatio?: number;
    testID?: string;
}
/**
 * Bottom sheet: petal top corners, drag handle with seed dot, drag-down to
 * dismiss, Seed Bloom entrance. Built on Modal + Animated (no native deps).
 */
export declare function Sheet({ visible, onClose, title, children, maxHeightRatio, testID, }: SheetProps): React.JSX.Element;
