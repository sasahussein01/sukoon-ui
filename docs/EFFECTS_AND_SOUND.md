# التأثيرات وLottie والصوت — Effects, Lottie & Sound

الطبقة «الحية» من سكون: تأثيرات احتفالية، رسوم متحركة أصلية، وأصوات واجهة
اختيارية — كلها تحترم تقليل الحركة وإرادة المستخدم.

## التأثيرات

### قصاصات البذور — `SukoonConfetti`

انفجار جزيئات على شكل بذور بألوان الهوية، للنجاحات والإنجازات:

```dart
SukoonConfetti.burst(context);

// أو كويدجت تتحكم فيه:
final confetti = SukoonConfettiController();
Stack(
  children: [
    content,
    SukoonConfetti(controller: confetti),
  ],
)
confetti.burst();
```

### عدّاد متحرك — `SukoonAnimatedCounter`

```dart
SukoonAnimatedCounter(value: 12840, suffix: ' نقطة')
SukoonAnimatedCounter(value: price, prefix: 'ج.م ', decimals: 2)
```

يعدّ بسلاسة على منحنى الإزهار كلما تغيّرت القيمة.

### خلفية متدرجة حية — `SukoonGradientMesh`

شبكة تدرجات ناعمة بألوان الـ preset تتنفس ببطء خلف المحتوى — مثالية
لشاشات الدخول والتعريف والموسيقى:

```dart
Stack(
  children: [
    const Positioned.fill(child: SukoonGradientMesh()),
    content,
  ],
)
```

### لمعة المسح — `SukoonShimmer`

```dart
SukoonShimmer(child: SukoonSkeletonList(itemCount: 4))
```

### سحب للتحديث بشكل بذرة — `SukoonPullRefresh`

```dart
SukoonPullRefresh(
  onRefresh: () async => loadData(),
  child: ListView(children: [/* ... */]),
)
```

تظهر بذرة تنمو وتتفتّح أثناء السحب بدل دوّارة تقليدية.

### إجراءات السحب — `SukoonSwipeAction`

```dart
SukoonSwipeAction(
  actions: [
    SukoonSwipeActionItem(
      icon: Icons.archive_rounded,
      label: 'أرشفة',
      onPressed: () {},
    ),
    SukoonSwipeActionItem(
      icon: Icons.delete_rounded,
      label: 'حذف',
      destructive: true,
      onPressed: () {},
    ),
  ],
  child: ListTile(title: const Text('عنصر قابل للسحب')),
)
```

### شريط متحرك — `SukoonMarquee`

```dart
SukoonMarquee(child: Text('عنوان طويل جدًا لا يتسع له العرض المتاح فيتحرك بهدوء'))
```

### الضغط المغناطيسي

```dart
SukoonPressable(
  magnetic: true,   // ينجذب العنصر بخفة نحو إصبع المستخدم
  onPressed: () {},
  child: /* ... */,
)
```

## رسوم Lottie الأصلية

تعتمد المكتبة على `lottie ^3.8.2`، وتضم **خمس رسوم متحركة أصلية صُنعت
خصيصًا لسكون** (ليست من مكتبات خارجية) في `assets/lottie/`، حرة الاستخدام
داخل تطبيقك:

| الملف | الويدجت | الاستخدام |
|---|---|---|
| `seed_loader.json` | `SukoonLoadingAnimation` | تحميل: بذرة تنبض وتتفتّح |
| `success_bloom.json` | `SukoonSuccessAnimation` | نجاح عملية، إتمام دفع |
| `heart_burst.json` | `SukoonHeartBurst` | إعجاب، إضافة للمفضلة |
| `empty_seed.json` | `SukoonEmptyAnimation` | حالة فارغة لطيفة |
| `onboarding_bloom.json` | `SukoonOnboardingAnimation` | شاشات التعريف |

```dart
const SukoonSuccessAnimation(size: 160)
const SukoonEmptyAnimation(size: 200)
const SukoonLoadingAnimation(size: 96)
```

### التحكم الكامل

```dart
final controller = SukoonLottieController();

SukoonLottie(
  asset: 'assets/lottie/success_bloom.json',
  controller: controller,
  repeat: false,
)

controller.play();
controller.pause();
controller.reverse();
controller.reset();
```

`SukoonLottie` يقبل أيضًا أصول Lottie الخاصة بتطبيقك (`asset:` من أصولك
أنت) بنفس التحكم. عند تفعيل **تقليل الحركة** في النظام تظهر الرسوم كإطار
ثابت بدل الحركة تلقائيًا.

## أصوات الواجهة

سبعة أصوات قصيرة **مُركّبة خصيصًا لسكون** (ملفات WAV أصلية في
`assets/sounds/`)، **معطّلة افتراضيًا** — الصوت قرار المستخدم، لا افتراض:

| الصوت | متى؟ |
|---|---|
| `SukoonSound.tap` | لمس زر أو عنصر |
| `SukoonSound.toggleOn` / `toggleOff` | تشغيل/إيقاف مفتاح |
| `SukoonSound.success` | نجاح عملية |
| `SukoonSound.error` | خطأ أو رفض |
| `SukoonSound.bloom` | تفتّح عنصر أو فتح الجزيرة |
| `SukoonSound.tick` | خطوة في سلايدر أو عدّاد |

```dart
// التفعيل اختياري تمامًا — مثلًا من إعدادات تطبيقك:
SukoonSounds.instance.enabled = true;
SukoonSounds.instance.volume = 0.6;   // 0.0 – 1.0

SukoonSounds.instance.play(SukoonSound.success);
```

### كيف يعمل الصوت تقنيًا؟

تُشغَّل الأصوات عبر قناة منصّة (platform channel) باسم `sukoon_ui/sounds`.
على أندرويد تُربط القناة بـ **SoundPool** في `MainActivity` (المثال الكامل
موجود في تطبيق `example`)، وعلى أي منصّة لا تربط القناة يتحول التشغيل إلى
**لا-عمل صامت وآمن** — لن يتعطل تطبيقك أبدًا بسبب الصوت.

### ربط أندرويد في تطبيقك

أضف هذا المقتطف إلى `MainActivity` في تطبيقك (Kotlin)، مع نسخ ملفات
`assets/sounds/*.wav` من المكتبة إلى `android/app/src/main/assets/sounds/`
أو تحميلها من أصول Flutter كما في المثال:

```kotlin
import android.media.AudioAttributes
import android.media.SoundPool
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var soundPool: SoundPool? = null
    private val soundIds = mutableMapOf<String, Int>()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        soundPool = SoundPool.Builder()
            .setMaxStreams(4)
            .setAudioAttributes(attrs)
            .build()

        // حمّل الأصوات من assets/sounds/
        listOf("tap", "toggle_on", "toggle_off", "success", "error", "bloom", "tick")
            .forEach { name ->
                assets.openFd("sounds/$name.wav").use { fd ->
                    soundIds[name] = soundPool!!.load(fd, 1)
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "sukoon_ui/sounds")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "play" -> {
                        val name = call.argument<String>("name")
                        val volume = call.argument<Double>("volume")?.toFloat() ?: 1f
                        soundIds[name]?.let { id ->
                            soundPool?.play(id, volume, volume, 1, 0, 1f)
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        soundPool?.release()
        super.onDestroy()
    }
}
```

> راجع `example/android` في المستودع للنسخة المرجعية الكاملة المطابقة
> لأسماء الملفات في المكتبة.

### إرشادات صوتية

- فعّل الصوت من إعداد واضح في تطبيقك، واتركه معطّلًا افتراضيًا.
- الصوت **يرافق** الحدث بصريًا ولا يحمل معلومة وحده أبدًا.
- مستوى صوت منخفض (0.4–0.7) يكفي؛ هذه لمسات، لا تنبيهات.
