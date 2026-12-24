import React from 'react';
import { type ViewStyle } from 'react-native';
export interface AvatarProps {
    /** Image URI; falls back to initials from `name`. */
    uri?: string;
    name?: string;
    size?: number;
    /** Presence dot: 'online' | 'away' | 'offline'. */
    presence?: 'online' | 'away' | 'offline';
    style?: ViewStyle;
    testID?: string;
}
/** Petal-cornered avatar with initials fallback and presence seed dot. */
export declare function Avatar({ uri, name, size, presence, style, testID }: AvatarProps): React.JSX.Element;
export interface BadgeProps {
    count?: number | string;
    /** Just a dot, no count. */
    dot?: boolean;
    color?: string;
    style?: ViewStyle;
}
/** Small count/dot badge in the seed gold (or error) role. */
export declare function Badge({ count, dot, color, style }: BadgeProps): React.JSX.Element;
