# BUILD_NOTES — تجميع الـ APK التجريبي

## على جهاز عادي (الطريقة الموصى بها)

```bash
cd example
flutter build apk --release
```

Gradle يجلب كل تبعيات AndroidX تلقائيًا. لا إعداد إضافي مطلوب:
مشروع `example/android` قياسي (AGP 9.3.1, Kotlin 2.4.20) ولا يحتاج
أي إعلان يدوي عن coroutines/lifecycle — تأتي انتقاليا عبر Flutter embedding.

## كراش v4 وسببه الجذري

الـ APK التجريبي v4 انهار عند الإطلاق على جهاز حقيقي:

```
java.lang.NoClassDefFoundError: Failed resolution of: Lkotlinx/coroutines/flow/StateFlowKt;
  at androidx.lifecycle.LifecycleRegistry.<init>
  at io.flutter.embedding.android.FlutterActivity.<init>
```

السبب: بيئة بنائنا تحجب TCP من Java فلا يعمل Gradle، فكنا نجمع الـ APK
يدويًا وندكس مجموعة جارات مختارة يدويًا — وغابت kotlinx-coroutines
(وكلاسات lifecycle-process/startup/profileinstaller وملف
`META-INF/services/kotlinx.coroutines.internal.MainDispatcherFactory`).
`LifecycleRegistry` نفسه يشير إلى `StateFlowKt`، وفي بناء Gradle تأتي
coroutines انتقاليا عبر `androidx.lifecycle:lifecycle-common:2.7.0`.

## إصلاح v5

1. `tool/resolve_deps.py` يحل شجرة التبعيات كاملة من POM الخاص بـ
   Flutter embedding ‏(1.0.0-6aa67838…) عبر بيانات Gradle `.module`
   (محاكاة اختيار variant للأندرويد، الأعلى إصدارًا يفوز).
2. `tool/build_apk.py` يفك كل AAR، يدمج manifests والموارد
   (aapt2 --extra-packages)، ينسخ META-INF/services، يدكس flutter.jar
   + كل الجارات معًا (multidex تلقائي)، zipalign + توقيع debug.
3. `tool/check_apk_dex.py` يفحص أن الكلاسات المطلوبة **معرّفة** داخل
   dex (قراءة class_defs) — فحص النصوص وحده يعطي إيجابيات كاذبة لأن
   الإشارة للكلاس موجودة حتى لو غاب تعريفه، وهو بالضبط فشل v4.
   يجب أن ينجح قبل أي إصدار:

```bash
python3 tool/check_apk_dex.py sukoon-ui-v6-demo.apk
```

نتيجة v5: ‏4797 كلاسًا معرّفًا، وكل الكلاسات المطلوبة موجودة
(StateFlowKt, MutableStateFlow, AndroidDispatcherFactory, Dispatchers,
kotlin Unit/Intrinsics, LifecycleRegistry/Owner, ViewModelStore,
ProcessLifecycleInitializer, ComponentActivity, FragmentActivity,
SavedStateRegistry, ContextCompat, InitializationProvider,
ProfileInstallerInitializer, FlutterActivity, FlutterEngine, MainActivity)
+ ملف services + libflutter/libapp + AssetManifest. نفس الفحص على
APK v4 يفشل (9 عناصر مفقودة).

تجميع Dart AOT:

```bash
cd example
flutter assemble --output=build/flutter_assemble \
  -dTargetPlatform=android-arm64 -dBuildMode=release \
  -dTargetFile=lib/main.dart \
  android_aot_bundle_release_android-arm64 copy_flutter_bundle
python3 ../tool/build_apk.py . <deps-dir> <work-dir> out.apk 6.0.0 6
```

## التبعيات المحلولة (37 مكتبة)

| المكتبة | الإصدار | الرابط |
|---|---|---|
| androidx.activity:activity | 1.8.1 | https://dl.google.com/dl/android/maven2/androidx/activity/activity/1.8.1/activity-1.8.1.aar |
| androidx.annotation:annotation-jvm | 1.8.1 | https://dl.google.com/dl/android/maven2/androidx/annotation/annotation-jvm/1.8.1/annotation-jvm-1.8.1.jar |
| androidx.arch.core:core-common | 2.2.0 | https://dl.google.com/dl/android/maven2/androidx/arch/core/core-common/2.2.0/core-common-2.2.0.jar |
| androidx.arch.core:core-runtime | 2.2.0 | https://dl.google.com/dl/android/maven2/androidx/arch/core/core-runtime/2.2.0/core-runtime-2.2.0.aar |
| androidx.collection:collection | 1.1.0 | https://dl.google.com/dl/android/maven2/androidx/collection/collection/1.1.0/collection-1.1.0.jar |
| androidx.concurrent:concurrent-futures | 1.1.0 | https://dl.google.com/dl/android/maven2/androidx/concurrent/concurrent-futures/1.1.0/concurrent-futures-1.1.0.jar |
| androidx.core:core | 1.13.1 | https://dl.google.com/dl/android/maven2/androidx/core/core/1.13.1/core-1.13.1.aar |
| androidx.core:core-ktx | 1.2.0 | https://dl.google.com/dl/android/maven2/androidx/core/core-ktx/1.2.0/core-ktx-1.2.0.aar |
| androidx.customview:customview | 1.0.0 | https://dl.google.com/dl/android/maven2/androidx/customview/customview/1.0.0/customview-1.0.0.aar |
| androidx.exifinterface:exifinterface | 1.4.1 | https://dl.google.com/dl/android/maven2/androidx/exifinterface/exifinterface/1.4.1/exifinterface-1.4.1.aar |
| androidx.fragment:fragment | 1.7.1 | https://dl.google.com/dl/android/maven2/androidx/fragment/fragment/1.7.1/fragment-1.7.1.aar |
| androidx.interpolator:interpolator | 1.0.0 | https://dl.google.com/dl/android/maven2/androidx/interpolator/interpolator/1.0.0/interpolator-1.0.0.aar |
| androidx.lifecycle:lifecycle-common | 2.7.0 | https://dl.google.com/dl/android/maven2/androidx/lifecycle/lifecycle-common/2.7.0/lifecycle-common-2.7.0.jar |
| androidx.lifecycle:lifecycle-common-java8 | 2.7.0 | https://dl.google.com/dl/android/maven2/androidx/lifecycle/lifecycle-common-java8/2.7.0/lifecycle-common-java8-2.7.0.jar |
| androidx.lifecycle:lifecycle-livedata | 2.0.0 | https://dl.google.com/dl/android/maven2/androidx/lifecycle/lifecycle-livedata/2.0.0/lifecycle-livedata-2.0.0.aar |
| androidx.lifecycle:lifecycle-livedata-core | 2.6.1 | https://dl.google.com/dl/android/maven2/androidx/lifecycle/lifecycle-livedata-core/2.6.1/lifecycle-livedata-core-2.6.1.aar |
| androidx.lifecycle:lifecycle-process | 2.7.0 | https://dl.google.com/dl/android/maven2/androidx/lifecycle/lifecycle-process/2.7.0/lifecycle-process-2.7.0.aar |
| androidx.lifecycle:lifecycle-runtime | 2.7.0 | https://dl.google.com/dl/android/maven2/androidx/lifecycle/lifecycle-runtime/2.7.0/lifecycle-runtime-2.7.0.aar |
| androidx.lifecycle:lifecycle-viewmodel | 2.6.1 | https://dl.google.com/dl/android/maven2/androidx/lifecycle/lifecycle-viewmodel/2.6.1/lifecycle-viewmodel-2.6.1.aar |
| androidx.lifecycle:lifecycle-viewmodel-savedstate | 2.6.1 | https://dl.google.com/dl/android/maven2/androidx/lifecycle/lifecycle-viewmodel-savedstate/2.6.1/lifecycle-viewmodel-savedstate-2.6.1.aar |
| androidx.loader:loader | 1.0.0 | https://dl.google.com/dl/android/maven2/androidx/loader/loader/1.0.0/loader-1.0.0.aar |
| androidx.profileinstaller:profileinstaller | 1.3.1 | https://dl.google.com/dl/android/maven2/androidx/profileinstaller/profileinstaller/1.3.1/profileinstaller-1.3.1.aar |
| androidx.savedstate:savedstate | 1.2.1 | https://dl.google.com/dl/android/maven2/androidx/savedstate/savedstate/1.2.1/savedstate-1.2.1.aar |
| androidx.startup:startup-runtime | 1.1.1 | https://dl.google.com/dl/android/maven2/androidx/startup/startup-runtime/1.1.1/startup-runtime-1.1.1.aar |
| androidx.tracing:tracing | 1.2.0 | https://dl.google.com/dl/android/maven2/androidx/tracing/tracing/1.2.0/tracing-1.2.0.aar |
| androidx.versionedparcelable:versionedparcelable | 1.1.1 | https://dl.google.com/dl/android/maven2/androidx/versionedparcelable/versionedparcelable/1.1.1/versionedparcelable-1.1.1.aar |
| androidx.viewpager:viewpager | 1.0.0 | https://dl.google.com/dl/android/maven2/androidx/viewpager/viewpager/1.0.0/viewpager-1.0.0.aar |
| androidx.window:window | 1.2.0 | https://dl.google.com/dl/android/maven2/androidx/window/window/1.2.0/window-1.2.0.aar |
| androidx.window:window-java | 1.2.0 | https://dl.google.com/dl/android/maven2/androidx/window/window-java/1.2.0/window-java-1.2.0.aar |
| androidx.window.extensions.core:core | 1.0.0 | https://dl.google.com/dl/android/maven2/androidx/window/extensions/core/core/1.0.0/core-1.0.0.aar |
| com.getkeepsafe.relinker:relinker | 1.4.5 | https://repo1.maven.org/maven2/com/getkeepsafe/relinker/relinker/1.4.5/relinker-1.4.5.aar |
| org.jetbrains.kotlin:kotlin-stdlib | 1.9.24 | https://repo1.maven.org/maven2/org/jetbrains/kotlin/kotlin-stdlib/1.9.24/kotlin-stdlib-1.9.24.jar |
| org.jetbrains.kotlin:kotlin-stdlib-jdk7 | 1.8.20 | https://repo1.maven.org/maven2/org/jetbrains/kotlin/kotlin-stdlib-jdk7/1.8.20/kotlin-stdlib-jdk7-1.8.20.jar |
| org.jetbrains.kotlin:kotlin-stdlib-jdk8 | 1.8.20 | https://repo1.maven.org/maven2/org/jetbrains/kotlin/kotlin-stdlib-jdk8/1.8.20/kotlin-stdlib-jdk8-1.8.20.jar |
| org.jetbrains.kotlinx:kotlinx-coroutines-android | 1.7.3 | https://repo1.maven.org/maven2/org/jetbrains/kotlinx/kotlinx-coroutines-android/1.7.3/kotlinx-coroutines-android-1.7.3.jar |
| org.jetbrains.kotlinx:kotlinx-coroutines-core-jvm | 1.7.3 | https://repo1.maven.org/maven2/org/jetbrains/kotlinx/kotlinx-coroutines-core-jvm/1.7.3/kotlinx-coroutines-core-jvm-1.7.3.jar |
| org.jspecify:jspecify | 1.0.0 | https://repo1.maven.org/maven2/org/jspecify/jspecify/1.0.0/jspecify-1.0.0.jar |

بذور إضافية صريحة: `kotlinx-coroutines-android:1.7.3` و
`kotlin-stdlib:1.9.24` (الأعلى يفوز على 1.7.1 القادمة انتقاليا).

## حدود صادقة

- الـ APK موقّع debug وarm64 فقط، والصور renders من golden tests
  لشاشات التطبيق الفعلية لا لقطات جهاز.
- لا محاكي/جهاز في بيئة البناء: إصلاح كلاس الكراش مثبت بفحص dex،
  لكن التشغيل الفعلي على جهاز يبقى بحاجة لتجربة مستخدم.
