# iOS edge-to-edge notes (Sukoon v72)

iOS has no opaque system bars to remove: the status bar is always
transparent and content already flows behind it and behind the
home indicator. What Sukoon handles for you:

- `SukoonSystemBars.styleFor(surface)` sets `statusBarBrightness`
  from surface luminance, so clock/battery icons flip dark/light
  automatically per screen (via `AnnotatedRegion` in
  `SukoonEdgeToEdge`, on by default in `SukoonApp`).
- `SukoonInsets.of(context)` reads the real safe-area insets
  (notch / Dynamic Island / home indicator) so the dock floats
  above the indicator and scroll content clears it.
- The Sukoon island pill is sized to merge with the Dynamic
  Island area instead of duplicating it.
- Motion: `SukoonPageRoute` / theme transitions give the same
  calm seed-bloom on iOS; the interactive swipe-back gesture is
  provided by the platform for fullscreen routes — keep
  `fullscreenDialog: false` for normal pages so it stays enabled.
- Reduced motion: iOS "Reduce Motion" surfaces through
  `MediaQuery.disableAnimations`, which every Sukoon motion
  widget already respects.

No Info.plist changes are required. If you use a custom
`UIViewControllerBasedStatusBarAppearance`, keep it `true`
(Flutter default) so the Dart overlay style keeps working.
