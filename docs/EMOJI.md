# إيموجي سكون الفاخر 🎭

إيموجي حقيقي جاهز ثلاثي الأبعاد ومتحرك، مضمّن في المكتبة — لا رسم
يدوي. منتقي بروح تيليجرام: بحث عربي/إنجليزي، تبويبات
(الرموز التعبيرية / الملصقات / صور متحركة)، فئات، أخيرة، درجات بشرة.

## المصدر والترخيص

- **Microsoft Fluent Emoji** من
  [github.com/microsoft/fluentui-emoji](https://github.com/microsoft/fluentui-emoji)
  برخصة **MIT** (© Microsoft Corporation). نص الرخصة في
  `assets/emoji/LICENSE-FluentEmoji.txt`.
- 334 إيموجي 3D (128px) + 141 نسخة درجة بشرة + 24 نسخة APNG
  متحركة مولّدة من الرسوم الثابتة (نبض/ارتداد/اهتزاز) لأهم الرموز.
  الحجم الكلي ~9.3MB. الويب يحمل مجموعة فرعية 146 إيموجي.
- مولّد قابل لإعادة التشغيل: `tool/generate_emoji_assets.py`.

## الاستخدام

```dart
// منتقي كامل في ورقة سفلية
SukoonEmojiButton(onPick: (e) => insert(e.unicode))

// إيموجي داخل نص
SukoonEmojiText('أحب سكون ❤️🔥')

// فقاعة إيموجي كبيرة متحركة بروح تيليجرام
SukoonBigEmojiBubble(emoji: SukoonEmojiRegistry.byUnicode('🔥')!)

// بحث عربي
SukoonEmojiRegistry.search('ضحك'); // 😂
```

## حزم ملصقاتك الخاصة

حزم تيليجرام التي يصنعها مستخدمون آخرون (مثل روابط
`t.me/addemoji/...`) لا يمكن تضمينها في المكتبة: حقوقها ووصولها
ليسا لنا. لكن إن كانت لديك حزمة تملك حقوقها، صدّر ملفاتها ثم
سجّلها:

```dart
final pack = SukoonStickerPack.fromAssets(
  id: 'my-pack', name: 'حزمتي',
  assetPaths: ['assets/stickers/fire.png', ...],
);
// أو من روابط: SukoonStickerPack.fromUrls(...)
SukoonEmojiPicker(onPick: ..., stickerPacks: [pack]);
```

## حدود صريحة

- لا أعلام دول (Fluent لا يشحنها) — 8 أعلام عامة فقط.
- درجات البشرة: افتراضي/فاتح/متوسط/داكن.
- تبويب «صور متحركة» = إيموجي APNG مضمّن، لا GIF خارجي.
