# Android edge-to-edge + predictive back (Sukoon v72)

Copy these three pieces into any Flutter Android app and the ugly
solid status/navigation bars disappear: content flows behind fully
transparent bars, icon brightness follows your surface (handled in
Dart by `SukoonSystemBars` / `SukoonApp(edgeToEdge: true)`, the
default).

## 1. AndroidManifest.xml — predictive back

```xml
<application
    android:enableOnBackInvokedCallback="true"
    ...>
```

## 2. res/values/styles.xml (values-night: light flags = false)

```xml
<style name="NormalTheme" parent="@android:style/Theme.Light.NoTitleBar">
    <item name="android:windowBackground">?android:colorBackground</item>
    <item name="android:statusBarColor">@android:color/transparent</item>
    <item name="android:navigationBarColor">@android:color/transparent</item>
    <item name="android:windowLightStatusBar">true</item>
    <item name="android:windowLightNavigationBar">true</item>
    <item name="android:enforceStatusBarContrast">false</item>
    <item name="android:enforceNavigationBarContrast">false</item>
</style>
```

## 3. MainActivity (Java; Kotlin equivalent below)

```java
@Override
protected void onCreate(Bundle savedInstanceState) {
    super.onCreate(savedInstanceState);
    Window window = getWindow();
    androidx.core.view.WindowCompat.setDecorFitsSystemWindows(window, false);
    window.setStatusBarColor(Color.TRANSPARENT);
    window.setNavigationBarColor(Color.TRANSPARENT);
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
        window.setStatusBarContrastEnforced(false);
        window.setNavigationBarContrastEnforced(false);
    }
}
```

Kotlin:

```kotlin
override fun onCreate(savedInstanceState: Bundle?) {
    super.onCreate(savedInstanceState)
    WindowCompat.setDecorFitsSystemWindows(window, false)
    window.statusBarColor = Color.TRANSPARENT
    window.navigationBarColor = Color.TRANSPARENT
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
        window.isStatusBarContrastEnforced = false
        window.isNavigationBarContrastEnforced = false
    }
}
```

## 4. Dart side (already the SukoonApp default)

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SukoonSystemBars.apply(SukoonHueWorld.sage.background);
  runApp(const SukoonApp(home: HomePage())); // edgeToEdge: true default
}
```

Notes: gesture pill vs three-button navigation both stay
transparent; `SukoonInsets.of(context)` tells you the inset sizes
and nav mode so docks float above the nav area and scroll content
clears it. Exact bar rendering varies by Android version/OEM —
some OEMs force a contrast scrim on three-button nav; disabling
contrast enforcement (above) removes it where the platform allows.
