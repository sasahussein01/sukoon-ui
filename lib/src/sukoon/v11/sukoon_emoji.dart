// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// إيموجي سكون البريميوم (v11) — نظام إيموجي بأسلوب تيليجرام بريميوم:
// رسوم ثلاثية الأبعاد حقيقية مدمجة (Microsoft Fluent Emoji، رخصة
// MIT — انظر assets/emoji/LICENSE-FluentEmoji.txt)، نسخ متحركة APNG
// لأهم الرموز، منتقي بورقة سفلية داكنة/ذهبية بتبويبات (الرموز
// التعبيرية / الملصقات / صور متحركة) وبحث عربي/إنجليزي ودرجات بشرة
// ومستخدمات أخيرة، فقاعة إيموجي كبيرة، انفجار تفاعلات، شريط تفاعلات،
// ونص يحوّل الإيموجي اليونيكود إلى صور داخل السطر. وحزم ملصقات
// قابلة للاستيراد: ضع ملفات حزمة تملك حقوقها (مثلًا حزمة تيليجرام
// صدّرتها بنفسك) وسجّلها بـ SukoonStickerPack — الحزم الجاهزة الخاصة
// بمستخدمين آخرين لا تُدمج هنا لعدم امتلاك حقوقها.
// Sukoon Premium Emoji (v11): a Telegram-Premium-style emoji system
// with real bundled 3D artwork (Microsoft Fluent Emoji, MIT — see
// assets/emoji/LICENSE-FluentEmoji.txt), looping APNG variants for
// hero emoji, a dark/gold bottom-sheet picker with tabs (emoji /
// stickers / animated), Arabic+English search, skin tones and
// recents, a big-emoji chat bubble, reaction bursts, a reaction bar,
// and inline emoji-in-text rendering. Sticker packs are importable:
// drop in files you have rights to (e.g. your own exported Telegram
// pack) and register a SukoonStickerPack — other users' ready-made
// packs are not bundled, as their rights are not ours to ship.
//
// ```dart
// SukoonEmojiButton(onPick: (e) => insert(e.unicode))
// SukoonEmojiText('أهلًا 🔥❤️ جاهز؟')
// SukoonBigEmojiBubble(emoji: SukoonEmojiRegistry.bySlug('fire')!)
// ```

import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../bottom_sheet.dart';
import '../../color_scheme.dart';
import '../../colors.dart';
import '../../icons.dart';
import '../../input_border.dart';
import '../../input_decorator.dart';
import '../../text_field.dart';
import '../../theme.dart';
import '../sukoon_tokens.dart';
import 'sukoon_emoji_data.dart';

// ---------------------------------------------------------------------------
// Categories & skin tones
// ---------------------------------------------------------------------------

/// فئات الإيموجي بترتيب المنتقي. (اسمها Premium لأن
/// SukoonEmojiCategory موجودة أصلًا في وحدة الإدخال الذكي.)
/// Emoji categories in picker order.
enum SukoonPremiumEmojiCategory {
  /// الوجوه والمشاعر.
  smileys('الوجوه والمشاعر', 'Smileys & emotion', 'face_with_tears_of_joy'),

  /// الأشخاص والأيدي.
  people('الأشخاص والأيدي', 'People & body', 'waving_hand'),

  /// الحيوانات والطبيعة.
  animals('الحيوانات والطبيعة', 'Animals & nature', 'cat_face'),

  /// الطعام والشراب.
  food('الطعام والشراب', 'Food & drink', 'pizza'),

  /// السفر والأماكن.
  travel('السفر والأماكن', 'Travel & places', 'rocket'),

  /// الأنشطة.
  activities('الأنشطة', 'Activities', 'soccer_ball'),

  /// الأشياء.
  objects('الأشياء', 'Objects', 'crown'),

  /// الرموز.
  symbols('الرموز', 'Symbols', 'star_and_crescent'),

  /// الأعلام.
  flags('الأعلام', 'Flags', 'chequered_flag');

  const SukoonPremiumEmojiCategory(
    this.arabicLabel,
    this.englishLabel,
    this.representativeSlug,
  );

  /// الاسم العربي للفئة.
  final String arabicLabel;

  /// English category name.
  final String englishLabel;

  /// Slug of the bundled emoji shown as this category's icon.
  final String representativeSlug;
}

/// درجة لون البشرة المفضلة لرموز الأيدي والأشخاص.
/// Preferred skin tone for hand/person emoji.
enum SukoonSkinTone {
  /// الافتراضية (صفراء).
  standard('افتراضي', 'Default'),

  /// فاتحة.
  light('فاتح', 'Light'),

  /// متوسطة.
  medium('متوسط', 'Medium'),

  /// داكنة.
  dark('داكن', 'Dark');

  const SukoonSkinTone(this.arabicLabel, this.englishLabel);

  /// الاسم العربي.
  final String arabicLabel;

  /// English name.
  final String englishLabel;
}

// ---------------------------------------------------------------------------
// Model & registry
// ---------------------------------------------------------------------------

/// إيموجي واحد مدمج: يونيكود، أسماء عربية/إنجليزية، ورسوم 3D.
/// One bundled emoji: unicode, Arabic/English names, 3D artwork.
class SukoonEmoji {
  /// ينشئ إيموجي. [assetPath] داخل حزمة sukoon_ui.
  /// Creates an emoji. [assetPath] lives inside the sukoon_ui package.
  const SukoonEmoji({
    required this.unicode,
    required this.slug,
    required this.name,
    required this.arabicName,
    required this.category,
    required this.assetPath,
    this.animatedAssetPath,
    this.skinToneAssets = const <SukoonSkinTone, String>{},
    this.keywords = const <String>[],
  });

  /// حرف اليونيكود (مثل 🔥) — ما يُدرج في النص.
  /// The unicode character (e.g. 🔥) — what gets inserted into text.
  final String unicode;

  /// معرّف ثابت مثل `fire`.
  /// Stable id such as `fire`.
  final String slug;

  /// الاسم الإنجليزي.
  /// English name.
  final String name;

  /// الاسم العربي.
  /// Arabic name.
  final String arabicName;

  /// الفئة.
  /// Category.
  final SukoonPremiumEmojiCategory category;

  /// مسار الصورة الثابتة 128px داخل الحزمة.
  /// Static 128px artwork path inside the package.
  final String assetPath;

  /// مسار نسخة APNG المتحركة إن وجدت.
  /// Looping APNG variant path, when available.
  final String? animatedAssetPath;

  /// نسخ درجات البشرة (فاتح/متوسط/داكن) إن وجدت.
  /// Skin-tone variants (light/medium/dark), when available.
  final Map<SukoonSkinTone, String> skinToneAssets;

  /// كلمات بحث إنجليزية إضافية.
  /// Extra English search keywords.
  final List<String> keywords;

  /// هل له نسخة متحركة؟
  /// Whether an animated variant exists.
  bool get hasAnimation => animatedAssetPath != null;

  /// هل يدعم درجات البشرة؟
  /// Whether skin-tone variants exist.
  bool get supportsSkinTone => skinToneAssets.isNotEmpty;

  /// مسار الصورة المناسب لدرجة البشرة.
  /// Artwork path for [tone] (falls back to the default art).
  String assetFor(SukoonSkinTone tone) => skinToneAssets[tone] ?? assetPath;

  @override
  bool operator ==(Object other) => other is SukoonEmoji && other.slug == slug;

  @override
  int get hashCode => slug.hashCode;

  @override
  String toString() => 'SukoonEmoji($unicode $slug)';
}

/// سجل الإيموجي المدمجة: تصفح وبحث عربي/إنجليزي وبحث باليونيكود.
/// Registry of bundled emoji: browse, Arabic/English search, lookup.
abstract final class SukoonEmojiRegistry {
  /// كل الإيموجي المدمجة مرتبة حسب الفئة.
  /// All bundled emoji, grouped by category.
  static const List<SukoonEmoji> all = sukoonBundledEmoji;

  /// الفئات بالترتيب.
  /// Categories in display order.
  static const List<SukoonPremiumEmojiCategory> categories =
      SukoonPremiumEmojiCategory.values;

  static final Map<String, SukoonEmoji> _bySlug = <String, SukoonEmoji>{
    for (final SukoonEmoji e in all) e.slug: e,
  };

  static final Map<String, SukoonEmoji> _byUnicode = <String, SukoonEmoji>{
    for (final SukoonEmoji e in all) _stripModifiers(e.unicode): e,
  };

  /// إيموجي الفئة [category].
  /// Emoji in [category].
  static List<SukoonEmoji> byCategory(SukoonPremiumEmojiCategory category) =>
      all.where((SukoonEmoji e) => e.category == category).toList();

  /// الإيموجي المتحركة فقط (تبويب «صور متحركة»).
  /// Animated emoji only (the "animated" tab).
  static List<SukoonEmoji> get animated =>
      all.where((SukoonEmoji e) => e.hasAnimation).toList();

  /// بحث بالمعرّف مثل `fire`.
  /// Lookup by slug such as `fire`.
  static SukoonEmoji? bySlug(String slug) => _bySlug[slug];

  /// بحث بحرف اليونيكود (يتجاهل محددات العرض ودرجات البشرة).
  /// Lookup by unicode char (ignores variation selectors/skin tones).
  static SukoonEmoji? byUnicode(String unicode) =>
      _byUnicode[_stripModifiers(unicode)];

  /// تطبيع نص البحث: أحرف صغيرة، إزالة التشكيل والتطويل، توحيد
  /// الهمزات والتاء المربوطة والألف المقصورة.
  /// Search normalization: lowercase, strip Arabic diacritics/tatweel,
  /// unify hamza forms, ة/ه and ى/ي.
  static String normalize(String input) {
    final StringBuffer out = StringBuffer();
    for (final int rune in input.toLowerCase().runes) {
      if (rune >= 0x064B && rune <= 0x0652 || rune == 0x0640) {
        continue; // diacritics / tatweel
      }
      out.writeCharCode(switch (rune) {
        0x0622 || 0x0623 || 0x0625 => 0x0627, // آ أ إ -> ا
        0x0629 => 0x0647, // ة -> ه
        0x0649 => 0x064A, // ى -> ي
        0x0624 => 0x0648, // ؤ -> و
        0x0626 => 0x064A, // ئ -> ي
        _ => rune,
      });
    }
    return out.toString().trim();
  }

  /// مرادفات عربية شائعة لأهم الرموز (بحث «ضحك» يجد 😂 مثلًا).
  /// Common Arabic synonyms for top emoji (searching "ضحك" finds 😂).
  static const Map<String, List<String>> arabicSynonyms =
      <String, List<String>>{
        'face_with_tears_of_joy': <String>['ضحك', 'هههه', 'موت ضحك'],
        'rolling_on_the_floor_laughing': <String>['ضحك', 'هههه'],
        'red_heart': <String>['حب', 'عشق', 'قلبي'],
        'heart_on_fire': <String>['حب', 'شغف', 'نار الحب'],
        'fire': <String>['لهب', 'حريق', 'مشعل', 'ولعة'],
        'thumbs_up': <String>['لايك', 'تمام', 'موافق', 'أحسنت'],
        'thumbs_down': <String>['ديسلايك', 'رفض'],
        'clapping_hands': <String>['تصفيق', 'برافو', 'أحسنت'],
        'folded_hands': <String>['دعاء', 'شكرا', 'رجاء', 'آمين'],
        'partying_face': <String>['حفلة', 'احتفال', 'عيد ميلاد'],
        'smiling_face_with_heart_eyes': <String>['حب', 'عشق', 'غرام'],
        'crying_face': <String>['حزن', 'بكاء', 'دموع'],
        'loudly_crying_face': <String>['حزن', 'بكاء', 'انهيار'],
        'angry_face': <String>['غضب', 'زعل', 'عصبية'],
        'sleeping_face': <String>['نوم', 'تعب', 'نعاس'],
        'thinking_face': <String>['تفكير', 'حيرة'],
        'rocket': <String>['انطلاق', 'فضاء', 'صاروخ'],
        'crown': <String>['ملك', 'ملكة', 'فخامة'],
        'money_bag': <String>['فلوس', 'مال', 'غنى'],
        'dollar_banknote': <String>['فلوس', 'دولار', 'مال'],
        'sparkles': <String>['بريق', 'لمعة', 'سحر'],
        'cat_face': <String>['قطة', 'بس'],
        'dog_face': <String>['كلب', 'جرو'],
        'pizza': <String>['بيتزا', 'أكل'],
        'hot_beverage': <String>['قهوة', 'شاي', 'كافيين'],
        'soccer_ball': <String>['كورة', 'كرة قدم', 'ماتش'],
        'mosque': <String>['جامع', 'صلاة', 'إسلام'],
        'kaaba': <String>['مكة', 'حج', 'عمرة'],
        'waving_hand': <String>['سلام', 'هاي', 'مرحبا'],
        'ok_hand': <String>['تمام', 'ممتاز', 'أوكي'],
        'victory_hand': <String>['نصر', 'سلام', 'فوز'],
        'flexed_biceps': <String>['قوة', 'عضلات', 'بطل'],
        'eyes': <String>['نظر', 'مراقبة', 'شايفك'],
        'ghost': <String>['شبح', 'رعب', 'هالوين'],
        'skull': <String>['موت', 'جمجمة', 'ضحك'],
      };

  /// بحث عربي/إنجليزي في الأسماء والكلمات المفتاحية؛ النتائج التي
  /// تبدأ بالاستعلام أولًا. استعلام فارغ يعيد الكل.
  /// Arabic/English search over names and keywords; prefix matches
  /// rank first. An empty query returns everything.
  static List<SukoonEmoji> search(String query) {
    final String q = normalize(query);
    if (q.isEmpty) {
      return all;
    }
    final SukoonEmoji? exact = byUnicode(query.trim());
    final List<SukoonEmoji> exactName = <SukoonEmoji>[];
    final List<SukoonEmoji> prefix = <SukoonEmoji>[];
    final List<SukoonEmoji> contains = <SukoonEmoji>[];
    for (final SukoonEmoji e in all) {
      if (e == exact) {
        continue;
      }
      final List<String> nameFields = <String>[
        normalize(e.arabicName),
        normalize(e.name),
        e.slug.replaceAll('_', ' '),
      ];
      final List<String> fields = <String>[
        ...nameFields,
        ...e.keywords,
        ...(arabicSynonyms[e.slug] ?? const <String>[]).map(normalize),
      ];
      if (nameFields.any((String f) => f == q)) {
        exactName.add(e);
      } else if (fields.any((String f) => f.startsWith(q))) {
        prefix.add(e);
      } else if (fields.any((String f) => f.contains(q))) {
        contains.add(e);
      }
    }
    return <SukoonEmoji>[?exact, ...exactName, ...prefix, ...contains];
  }

  static String _stripModifiers(String s) {
    final StringBuffer out = StringBuffer();
    for (final int rune in s.runes) {
      if (rune == 0xFE0F || (rune >= 0x1F3FB && rune <= 0x1F3FF)) {
        continue;
      }
      out.writeCharCode(rune);
    }
    return out.toString();
  }
}

// ---------------------------------------------------------------------------
// Rendering
// ---------------------------------------------------------------------------

/// صورة إيموجي بريميوم (3D، وAPNG متحركة إن توفرت). تحترم تقليل
/// الحركة فتعرض الثابتة، وتسقط لحرف اليونيكود عند أي خطأ.
/// Premium emoji image (3D, animated APNG when available). Honors
/// reduced motion with the static art and falls back to the unicode
/// character on any load error.
class SukoonEmojiImage extends StatelessWidget {
  /// ينشئ صورة إيموجي.
  /// Creates an emoji image.
  const SukoonEmojiImage({
    super.key,
    required this.emoji,
    this.size = 32,
    this.animated = true,
    this.skinTone = SukoonSkinTone.standard,
  });

  /// الإيموجي.
  final SukoonEmoji emoji;

  /// الحجم بالبكسل المنطقي.
  /// Logical size.
  final double size;

  /// تشغيل النسخة المتحركة إن وجدت.
  /// Play the animated variant when present.
  final bool animated;

  /// درجة البشرة.
  /// Skin tone.
  final SukoonSkinTone skinTone;

  @override
  Widget build(BuildContext context) {
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    final bool useAnimated = animated && emoji.hasAnimation && !reduceMotion;
    final String path = useAnimated
        ? emoji.animatedAssetPath!
        : emoji.assetFor(skinTone);
    return Semantics(
      label: emoji.arabicName,
      image: true,
      child: Image.asset(
        path,
        package: 'sukoon_ui',
        width: size,
        height: size,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        errorBuilder: (BuildContext context, Object error, StackTrace? stack) =>
            SizedBox(
              width: size,
              height: size,
              child: Center(
                child: Text(
                  emoji.unicode,
                  style: TextStyle(fontSize: size * 0.8),
                ),
              ),
            ),
      ),
    );
  }
}

/// نص يحوّل الإيموجي اليونيكود المعروفة إلى صور بريميوم داخل السطر،
/// ويبقي الباقي نصًا عاديًا (مع درجات بشرة إن كُتبت).
/// Text that renders known unicode emoji as inline premium images,
/// keeping the rest as plain text (skin-tone modifiers honored).
class SukoonEmojiText extends StatelessWidget {
  /// ينشئ نصًا بإيموجي مدمجة.
  /// Creates text with inline emoji.
  const SukoonEmojiText(
    this.text, {
    super.key,
    this.style,
    this.emojiSize,
    this.animated = false,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  /// النص الخام.
  /// Raw text.
  final String text;

  /// نمط النص.
  /// Text style.
  final TextStyle? style;

  /// حجم الإيموجي؛ الافتراضي 1.25× حجم الخط.
  /// Emoji size; defaults to 1.25x the font size.
  final double? emojiSize;

  /// تشغيل المتحركة داخل النص (افتراضيًا ثابتة لأداء القوائم).
  /// Animate inline emoji (static by default for list performance).
  final bool animated;

  /// محاذاة النص.
  final TextAlign? textAlign;

  /// أقصى عدد أسطر.
  final int? maxLines;

  /// سلوك الفيض.
  final TextOverflow? overflow;

  /// يفكك [text] إلى مقاطع نص/إيموجي — مفيد للاختبار وإعادة الاستخدام.
  /// Splits [text] into text/emoji segments (testable, reusable).
  static List<({String text, SukoonEmoji? emoji, SukoonSkinTone tone})>
  segments(String text) {
    final List<({String text, SukoonEmoji? emoji, SukoonSkinTone tone})> out =
        <({String text, SukoonEmoji? emoji, SukoonSkinTone tone})>[];
    final List<int> runes = text.runes.toList();
    final StringBuffer plain = StringBuffer();
    void flush() {
      if (plain.isNotEmpty) {
        out.add((
          text: plain.toString(),
          emoji: null,
          tone: SukoonSkinTone.standard,
        ));
        plain.clear();
      }
    }

    int i = 0;
    while (i < runes.length) {
      SukoonEmoji? match;
      int matchLength = 0;
      SukoonSkinTone tone = SukoonSkinTone.standard;
      // Longest registry match starting here (ZWJ sequences included).
      for (int len = math.min(10, runes.length - i); len >= 1; len--) {
        final String candidate = String.fromCharCodes(
          runes.sublist(i, i + len),
        );
        final SukoonEmoji? found = SukoonEmojiRegistry.byUnicode(candidate);
        if (found != null &&
            SukoonEmojiRegistry._stripModifiers(candidate) ==
                SukoonEmojiRegistry._stripModifiers(found.unicode)) {
          match = found;
          matchLength = len;
          break;
        }
      }
      if (match == null) {
        plain.writeCharCode(runes[i]);
        i++;
        continue;
      }
      // Tone modifier may already sit inside the matched candidate.
      for (final int rune in runes.sublist(i, i + matchLength)) {
        if (rune >= 0x1F3FB && rune <= 0x1F3FF) {
          tone = switch (rune) {
            0x1F3FB || 0x1F3FC => SukoonSkinTone.light,
            0x1F3FD => SukoonSkinTone.medium,
            _ => SukoonSkinTone.dark,
          };
        }
      }
      // Consume a trailing skin-tone modifier / variation selector.
      int j = i + matchLength;
      while (j < runes.length &&
          (runes[j] == 0xFE0F ||
              (runes[j] >= 0x1F3FB && runes[j] <= 0x1F3FF))) {
        if (runes[j] >= 0x1F3FB && runes[j] <= 0x1F3FF) {
          tone = switch (runes[j]) {
            0x1F3FB || 0x1F3FC => SukoonSkinTone.light,
            0x1F3FD => SukoonSkinTone.medium,
            _ => SukoonSkinTone.dark,
          };
        }
        j++;
      }
      flush();
      out.add((
        text: String.fromCharCodes(runes.sublist(i, j)),
        emoji: match,
        tone: tone,
      ));
      i = j;
    }
    flush();
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle effective = style ?? DefaultTextStyle.of(context).style;
    final double size = emojiSize ?? (effective.fontSize ?? 16) * 1.25;
    return Text.rich(
      TextSpan(
        style: effective,
        children: <InlineSpan>[
          for (final ({String text, SukoonEmoji? emoji, SukoonSkinTone tone})
              segment
              in segments(text))
            if (segment.emoji == null)
              TextSpan(text: segment.text)
            else
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: SukoonEmojiImage(
                  emoji: segment.emoji!,
                  size: size,
                  animated: animated,
                  skinTone: segment.tone,
                ),
              ),
        ],
      ),
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

/// فقاعة إيموجي كبيرة بأسلوب المحادثة الذهبية/الداكنة: إيموجي متحرك
/// كبير يطفو بهدوء، مع وقت وعلامتي قراءة اختياريين.
/// Big-emoji message bubble in the gold/dark chat style: a large
/// animated emoji with a gentle float, optional time + read ticks.
class SukoonBigEmojiBubble extends StatefulWidget {
  /// ينشئ فقاعة إيموجي كبيرة.
  /// Creates a big-emoji bubble.
  const SukoonBigEmojiBubble({
    super.key,
    required this.emoji,
    this.size = 112,
    this.mine = true,
    this.timeLabel,
    this.read = true,
    this.animated = true,
    this.skinTone = SukoonSkinTone.standard,
  });

  /// الإيموجي.
  final SukoonEmoji emoji;

  /// حجم الإيموجي.
  /// Emoji size.
  final double size;

  /// رسالتي (ذهبية) أم رسالة الطرف الآخر (داكنة)؟
  /// Mine (gold) or theirs (dark surface)?
  final bool mine;

  /// نص الوقت مثل «5:09 م».
  /// Time label such as "5:09 PM".
  final String? timeLabel;

  /// إظهار علامتي القراءة.
  /// Show read ticks.
  final bool read;

  /// تشغيل الحركة.
  /// Animate.
  final bool animated;

  /// درجة البشرة.
  final SukoonSkinTone skinTone;

  @override
  State<SukoonBigEmojiBubble> createState() => _SukoonBigEmojiBubbleState();
}

class _SukoonBigEmojiBubbleState extends State<SukoonBigEmojiBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    if (widget.animated && !reduce) {
      _float.repeat(reverse: true);
    } else {
      _float.stop();
      _float.value = 0.5;
    }
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool dark = scheme.brightness == Brightness.dark;
    final Color goldA = dark
        ? const Color(0xFFF2C063)
        : const Color(0xFFE8B04B);
    final Color goldB = dark
        ? const Color(0xFFD99A35)
        : const Color(0xFFC98A24);
    final BorderRadiusDirectional radius = BorderRadiusDirectional.only(
      topStart: const Radius.circular(SukoonRadius.lg),
      topEnd: const Radius.circular(SukoonRadius.lg),
      bottomStart: Radius.circular(
        widget.mine ? SukoonRadius.lg : SukoonRadius.xs,
      ),
      bottomEnd: Radius.circular(
        widget.mine ? SukoonRadius.xs : SukoonRadius.lg,
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: widget.mine
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[goldA, goldB],
              )
            : null,
        color: widget.mine ? null : scheme.surfaceContainerHighest,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: (widget.mine ? goldB : scheme.shadow).withValues(
              alpha: 0.28,
            ),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          AnimatedBuilder(
            animation: _float,
            builder: (BuildContext context, Widget? child) {
              final double t = Curves.easeInOut.transform(_float.value);
              return Transform.translate(
                offset: Offset(0, -5 + 10 * t),
                child: Transform.scale(scale: 0.98 + 0.04 * t, child: child),
              );
            },
            child: SukoonEmojiImage(
              emoji: widget.emoji,
              size: widget.size,
              animated: widget.animated,
              skinTone: widget.skinTone,
            ),
          ),
          if (widget.timeLabel != null) ...<Widget>[
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  widget.timeLabel!,
                  style: TextStyle(
                    fontSize: 11,
                    color: widget.mine
                        ? const Color(0xFF5C3D08)
                        : scheme.onSurfaceVariant,
                  ),
                ),
                if (widget.mine && widget.read) ...<Widget>[
                  const SizedBox(width: 3),
                  const Icon(
                    Icons.done_all,
                    size: 14,
                    color: Color(0xFF5C3D08),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reactions
// ---------------------------------------------------------------------------

/// تفاعل واحد: إيموجي وعدّاد وحالة اختيار.
/// One reaction: emoji, count, selected state.
class SukoonReaction {
  /// ينشئ تفاعلًا.
  /// Creates a reaction.
  const SukoonReaction({
    required this.emoji,
    this.count = 0,
    this.selected = false,
  });

  /// الإيموجي.
  final SukoonEmoji emoji;

  /// عدد المتفاعلين.
  /// Reactor count.
  final int count;

  /// هل تفاعلت أنا؟
  /// Whether I reacted.
  final bool selected;

  /// نسخة معدّلة.
  /// Modified copy.
  SukoonReaction copyWith({int? count, bool? selected}) => SukoonReaction(
    emoji: emoji,
    count: count ?? this.count,
    selected: selected ?? this.selected,
  );
}

/// شريط تفاعلات متحرك: حبوب بعدّادات، والمختار يقفز بإطار ذهبي.
/// Animated reaction bar: count pills; the selected one pops with a
/// golden ring.
class SukoonEmojiReactionBar extends StatelessWidget {
  /// ينشئ شريط تفاعلات.
  /// Creates a reaction bar.
  const SukoonEmojiReactionBar({
    super.key,
    required this.reactions,
    this.onTap,
    this.emojiSize = 22,
  });

  /// التفاعلات.
  final List<SukoonReaction> reactions;

  /// عند النقر على تفاعل.
  /// Reaction tapped.
  final ValueChanged<SukoonReaction>? onTap;

  /// حجم الإيموجي.
  final double emojiSize;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool dark = scheme.brightness == Brightness.dark;
    final Color gold = dark ? SukoonColors.darkSeed : SukoonColors.lightSeed;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: <Widget>[
        for (final SukoonReaction reaction in reactions)
          Semantics(
            button: true,
            selected: reaction.selected,
            label: '${reaction.emoji.arabicName} ${reaction.count}',
            child: GestureDetector(
              onTap: onTap == null
                  ? null
                  : () {
                      HapticFeedback.selectionClick();
                      onTap!(reaction);
                    },
              child: AnimatedScale(
                scale: reaction.selected ? 1.08 : 1,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutBack,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                    color: reaction.selected
                        ? gold.withValues(alpha: dark ? 0.24 : 0.18)
                        : scheme.surfaceContainerHighest.withValues(alpha: 0.7),
                    border: Border.all(
                      color: reaction.selected
                          ? gold
                          : scheme.outlineVariant.withValues(alpha: 0.6),
                      width: reaction.selected ? 1.4 : 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      SukoonEmojiImage(
                        emoji: reaction.emoji,
                        size: emojiSize,
                        animated: reaction.selected,
                      ),
                      if (reaction.count > 0) ...<Widget>[
                        const SizedBox(width: 5),
                        Text(
                          '${reaction.count}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: reaction.selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: scheme.onSurface,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// انفجار تفاعلات: جسيمات إيموجي تتطاير من المركز فوق المحتوى.
/// Reaction burst: emoji particles exploding from the center over
/// [child]. Plays on mount (remount with a new key to replay), or use
/// [SukoonReactionBurst.show] as a one-shot overlay.
class SukoonReactionBurst extends StatefulWidget {
  /// ينشئ انفجار تفاعلات.
  /// Creates a reaction burst.
  const SukoonReactionBurst({
    super.key,
    required this.emoji,
    this.child,
    this.count = 18,
    this.duration = const Duration(milliseconds: 1600),
    this.onDone,
  });

  /// إيموجي الجسيمات.
  final SukoonEmoji emoji;

  /// المحتوى أسفل الانفجار.
  /// Content under the burst.
  final Widget? child;

  /// عدد الجسيمات.
  /// Particle count.
  final int count;

  /// مدة الانفجار.
  /// Burst duration.
  final Duration duration;

  /// عند انتهاء الحركة.
  /// Called when the burst finishes.
  final VoidCallback? onDone;

  /// يعرض انفجارًا لمرة واحدة فوق الشاشة كلها.
  /// Shows a one-shot burst over the whole screen.
  static void show(BuildContext context, SukoonEmoji emoji, {int count = 22}) {
    final OverlayState overlay = Overlay.of(context);
    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (BuildContext context) => IgnorePointer(
        child: SukoonReactionBurst(
          emoji: emoji,
          count: count,
          onDone: entry.remove,
        ),
      ),
    );
    overlay.insert(entry);
  }

  @override
  State<SukoonReactionBurst> createState() => _SukoonReactionBurstState();
}

class _SukoonReactionBurstState extends State<SukoonReactionBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final List<({double angle, double speed, double size, double spin})>
  _particles = <({double angle, double speed, double size, double spin})>[
    for (int i = 0; i < widget.count; i++)
      (
        angle: (i / widget.count) * math.pi * 2 + (i % 5) * 0.21,
        speed: 0.55 + (i % 7) * 0.09,
        size: 22.0 + (i % 4) * 9,
        spin: (i.isEven ? 1 : -1) * (0.4 + (i % 3) * 0.35),
      ),
  ];

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) {
        widget.onDone?.call();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => widget.onDone?.call(),
      );
    } else if (!_controller.isAnimating && _controller.value == 0) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        ?widget.child,
        AnimatedBuilder(
          animation: _controller,
          builder: (BuildContext context, Widget? _) {
            final double t = _controller.value;
            if (t >= 1) {
              return const SizedBox.expand();
            }
            return LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final Offset center = Offset(
                  constraints.maxWidth / 2,
                  constraints.maxHeight / 2,
                );
                final double reach =
                    math.min(constraints.maxWidth, constraints.maxHeight) *
                    0.42;
                return Stack(
                  children: <Widget>[
                    for (final ({
                          double angle,
                          double speed,
                          double size,
                          double spin,
                        })
                        p
                        in _particles)
                      Positioned(
                        left:
                            center.dx +
                            math.cos(p.angle) *
                                reach *
                                p.speed *
                                Curves.easeOutCubic.transform(t) -
                            p.size / 2,
                        top:
                            center.dy +
                            math.sin(p.angle) *
                                reach *
                                p.speed *
                                Curves.easeOutCubic.transform(t) +
                            90 * t * t -
                            p.size / 2,
                        child: Opacity(
                          opacity: (1 - t * t).clamp(0, 1),
                          child: Transform.rotate(
                            angle: p.spin * t * math.pi,
                            child: Transform.scale(
                              scale: 0.5 + 0.7 * math.sin(math.pi * t),
                              child: SukoonEmojiImage(
                                emoji: widget.emoji,
                                size: p.size,
                                animated: false,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Sticker packs (import your own)
// ---------------------------------------------------------------------------

/// ملصق واحد: صورة من أصول تطبيقك أو من رابط، مع إيموجي مرتبط.
/// One sticker: an image from your app assets or a URL, plus its
/// associated emoji.
class SukoonSticker {
  /// ينشئ ملصقًا من مسار أصل أو رابط (أحدهما مطلوب).
  /// Creates a sticker from an asset path or URL (one is required).
  const SukoonSticker({
    this.assetPath,
    this.networkUrl,
    this.emojiUnicode,
    this.label,
    this.package,
  }) : assert(
         assetPath != null || networkUrl != null,
         'assetPath أو networkUrl مطلوب',
       );

  /// مسار الصورة في أصول تطبيقك (PNG/WebP/GIF/APNG).
  /// Image path in your app assets (PNG/WebP/GIF/APNG).
  final String? assetPath;

  /// رابط صورة شبكية.
  /// Network image URL.
  final String? networkUrl;

  /// الإيموجي المرتبط (للبحث والاقتراح).
  /// Associated emoji (search/suggestion).
  final String? emojiUnicode;

  /// اسم وصفي.
  /// Descriptive label.
  final String? label;

  /// حزمة الأصل إن كان من حزمة أخرى.
  /// Asset package, when the art ships in another package.
  final String? package;

  /// يعرض الملصق بحجم [size].
  /// Renders the sticker at [size].
  Widget buildImage({double size = 72}) {
    final Widget fallback = SizedBox(
      width: size,
      height: size,
      child: Center(
        child: Text(
          emojiUnicode ?? '🩷',
          style: TextStyle(fontSize: size * 0.6),
        ),
      ),
    );
    if (networkUrl != null) {
      return Image.network(
        networkUrl!,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return Image.asset(
      assetPath!,
      package: package,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => fallback,
    );
  }
}

/// حزمة ملصقات قابلة للاستيراد.
///
/// استيراد حزمة تيليجرام تملك حقوقها: صدّر ملفات الحزمة (عبر بوت
/// إدارة الملصقات أو أداة تصدير)، ضع الصور في `assets/stickers/`
/// بتطبيقك وأعلنها في pubspec، ثم سجّل الحزمة:
///
/// ```dart
/// const pack = SukoonStickerPack.fromAssets(
///   id: 'my-pack', name: 'حزمتي', arabicName: 'حزمتي الذهبية',
///   assetPaths: ['assets/stickers/1.webp', 'assets/stickers/2.webp'],
/// );
/// SukoonEmojiPicker(onPick: ..., stickerPacks: [pack])
/// ```
///
/// أو من روابط بـ [SukoonStickerPack.fromUrls]. الحزم الجاهزة الخاصة
/// بمستخدمين آخرين (روابط addemoji مثلًا) لا تُدمج في المكتبة؛
/// حقوقها لأصحابها، والاستيراد مسؤوليتك.
/// An importable sticker pack.
///
/// To import a Telegram pack you have rights to: export its files
/// (via the sticker bot or an export tool), put the images in your
/// app's `assets/stickers/`, declare them in pubspec, then register
/// the pack with [SukoonStickerPack.fromAssets] (or
/// [SukoonStickerPack.fromUrls]) and pass it to [SukoonEmojiPicker].
/// Other users' ready-made packs (e.g. addemoji links) are not
/// bundled in this library — their rights belong to their creators,
/// and importing is your responsibility.
class SukoonStickerPack {
  /// ينشئ حزمة ملصقات.
  /// Creates a sticker pack.
  const SukoonStickerPack({
    required this.id,
    required this.name,
    required this.arabicName,
    required this.stickers,
    this.cover,
  });

  /// حزمة من مسارات أصول تطبيقك.
  /// A pack from your app asset paths.
  factory SukoonStickerPack.fromAssets({
    required String id,
    required String name,
    required String arabicName,
    required List<String> assetPaths,
    List<String>? emojiUnicodes,
    String? package,
  }) => SukoonStickerPack(
    id: id,
    name: name,
    arabicName: arabicName,
    stickers: <SukoonSticker>[
      for (int i = 0; i < assetPaths.length; i++)
        SukoonSticker(
          assetPath: assetPaths[i],
          package: package,
          emojiUnicode: emojiUnicodes != null && i < emojiUnicodes.length
              ? emojiUnicodes[i]
              : null,
        ),
    ],
  );

  /// حزمة من روابط صور.
  /// A pack from image URLs.
  factory SukoonStickerPack.fromUrls({
    required String id,
    required String name,
    required String arabicName,
    required List<String> urls,
    List<String>? emojiUnicodes,
  }) => SukoonStickerPack(
    id: id,
    name: name,
    arabicName: arabicName,
    stickers: <SukoonSticker>[
      for (int i = 0; i < urls.length; i++)
        SukoonSticker(
          networkUrl: urls[i],
          emojiUnicode: emojiUnicodes != null && i < emojiUnicodes.length
              ? emojiUnicodes[i]
              : null,
        ),
    ],
  );

  /// معرّف الحزمة.
  final String id;

  /// الاسم الإنجليزي.
  final String name;

  /// الاسم العربي.
  final String arabicName;

  /// الملصقات.
  final List<SukoonSticker> stickers;

  /// ملصق الغلاف؛ الافتراضي أول ملصق.
  /// Cover sticker; defaults to the first sticker.
  final SukoonSticker? cover;

  /// الغلاف الفعلي.
  /// Effective cover.
  SukoonSticker? get effectiveCover =>
      cover ?? (stickers.isEmpty ? null : stickers.first);
}

/// حزم الملصقات المدمجة (من رسوم Fluent المدمجة نفسها).
/// Bundled sticker packs (built from the bundled Fluent art).
abstract final class SukoonStickerPacks {
  static SukoonStickerPack _fromSlugs(
    String id,
    String name,
    String arabicName,
    List<String> slugs,
  ) => SukoonStickerPack(
    id: id,
    name: name,
    arabicName: arabicName,
    stickers: <SukoonSticker>[
      for (final String slug in slugs)
        if (SukoonEmojiRegistry.bySlug(slug) case final SukoonEmoji emoji)
          SukoonSticker(
            assetPath: emoji.animatedAssetPath ?? emoji.assetPath,
            package: 'sukoon_ui',
            emojiUnicode: emoji.unicode,
            label: emoji.arabicName,
          ),
    ],
  );

  /// حزمة «سكون الذهبية»: أهم الرموز المتحركة كملصقات كبيرة.
  /// "Sukoon Gold": hero animated emoji as large stickers.
  static final SukoonStickerPack sukoonGold = _fromSlugs(
    'sukoon-gold',
    'Sukoon Gold',
    'سكون الذهبية',
    <String>[
      'fire',
      'heart_on_fire',
      'red_heart',
      'crown',
      'trophy',
      'sparkles',
      'party_popper',
      'confetti_ball',
      'rocket',
      'glowing_star',
      'hundred_points',
      'collision',
    ],
  );

  /// حزمة «وجوه سكون»: وجوه معبّرة كملصقات.
  /// "Sukoon Faces": expressive faces as stickers.
  static final SukoonStickerPack sukoonFaces = _fromSlugs(
    'sukoon-faces',
    'Sukoon Faces',
    'وجوه سكون',
    <String>[
      'face_with_tears_of_joy',
      'rolling_on_the_floor_laughing',
      'partying_face',
      'smiling_face_with_heart_eyes',
      'star_struck',
      'exploding_head',
      'smiling_face_with_sunglasses',
      'pleading_face',
      'loudly_crying_face',
      'angry_face',
      'ghost',
      'robot',
    ],
  );

  /// كل الحزم المدمجة.
  /// All bundled packs.
  static List<SukoonStickerPack> get bundled => <SukoonStickerPack>[
    sukoonGold,
    sukoonFaces,
  ];
}

// ---------------------------------------------------------------------------
// Picker
// ---------------------------------------------------------------------------

/// تبويبات المنتقي بأسلوب تيليجرام.
/// Picker tabs, Telegram style.
enum SukoonEmojiPickerTab {
  /// الرموز التعبيرية.
  emoji('الرموز التعبيرية', 'Emoji'),

  /// الملصقات.
  stickers('الملصقات', 'Stickers'),

  /// صور متحركة (إيموجي APNG متحركة).
  animated('صور متحركة', 'Animated');

  const SukoonEmojiPickerTab(this.arabicLabel, this.englishLabel);

  /// الاسم العربي.
  final String arabicLabel;

  /// English name.
  final String englishLabel;
}

/// منتقي إيموجي بريميوم بأسلوب تيليجرام: بحث عربي/إنجليزي، تبويبات
/// (الرموز التعبيرية / الملصقات / صور متحركة)، صف فئات، شبكة،
/// مستخدمات أخيرة، ومحدد درجات بشرة.
/// Premium Telegram-style emoji picker: Arabic/English search, tabs
/// (emoji / stickers / animated), category row, grid, recents, and a
/// skin-tone selector.
class SukoonEmojiPicker extends StatefulWidget {
  /// ينشئ منتقي إيموجي.
  /// Creates an emoji picker.
  const SukoonEmojiPicker({
    super.key,
    required this.onPick,
    this.onStickerPick,
    this.stickerPacks,
    this.recent = const <SukoonEmoji>[],
    this.onRecentChanged,
    this.initialSkinTone = SukoonSkinTone.standard,
    this.onSkinToneChanged,
    this.height = 430,
    this.columns = 8,
    this.arabic = true,
  });

  /// عند اختيار إيموجي.
  /// Emoji picked.
  final ValueChanged<SukoonEmoji> onPick;

  /// عند اختيار ملصق.
  /// Sticker picked.
  final ValueChanged<SukoonSticker>? onStickerPick;

  /// حزم الملصقات؛ الافتراضي الحزم المدمجة. مرّر حزمك المستوردة هنا.
  /// Sticker packs; defaults to the bundled packs. Pass your
  /// imported packs here.
  final List<SukoonStickerPack>? stickerPacks;

  /// المستخدمات أخيرة (تُحدّث داخليًا وتُبلّغ عبر [onRecentChanged]).
  /// Recents (kept in memory, reported via [onRecentChanged]).
  final List<SukoonEmoji> recent;

  /// عند تغيّر المستخدمات أخيرة (احفظها إن شئت).
  /// Recents changed (persist them if you like).
  final ValueChanged<List<SukoonEmoji>>? onRecentChanged;

  /// درجة البشرة الابتدائية.
  /// Initial skin tone.
  final SukoonSkinTone initialSkinTone;

  /// عند تغيّر درجة البشرة.
  /// Skin tone changed.
  final ValueChanged<SukoonSkinTone>? onSkinToneChanged;

  /// ارتفاع المنتقي.
  /// Picker height.
  final double height;

  /// أعمدة الشبكة.
  /// Grid columns.
  final int columns;

  /// واجهة عربية (افتراضي) أم إنجليزية.
  /// Arabic UI (default) or English.
  final bool arabic;

  @override
  State<SukoonEmojiPicker> createState() => _SukoonEmojiPickerState();
}

class _SukoonEmojiPickerState extends State<SukoonEmojiPicker> {
  SukoonEmojiPickerTab _tab = SukoonEmojiPickerTab.emoji;
  SukoonPremiumEmojiCategory _category = SukoonPremiumEmojiCategory.smileys;
  late SukoonSkinTone _tone = widget.initialSkinTone;
  late List<SukoonEmoji> _recent = List<SukoonEmoji>.of(widget.recent);
  String _query = '';
  int _packIndex = 0;

  List<SukoonStickerPack> get _packs =>
      widget.stickerPacks ?? SukoonStickerPacks.bundled;

  void _pick(SukoonEmoji emoji) {
    HapticFeedback.selectionClick();
    setState(() {
      _recent = <SukoonEmoji>[
        emoji,
        ..._recent.where((SukoonEmoji e) => e != emoji),
      ].take(24).toList();
    });
    widget.onRecentChanged?.call(List<SukoonEmoji>.unmodifiable(_recent));
    widget.onPick(emoji);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final bool dark = scheme.brightness == Brightness.dark;
    final Color gold = dark ? SukoonColors.darkSeed : SukoonColors.lightSeed;
    return SizedBox(
      height: widget.height,
      child: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: (String value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: widget.arabic
                    ? 'ابحث عن إيموجي… نار، قلب، ضحك'
                    : 'Search emoji… fire, heart, laugh',
                prefixIcon: const Icon(Icons.search, size: 20),
                isDense: true,
                filled: true,
                fillColor: scheme.surfaceContainerHighest.withValues(
                  alpha: 0.55,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(SukoonRadius.pill),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
            ),
          ),
          if (_tab == SukoonEmojiPickerTab.emoji && _query.isEmpty)
            _categoryRow(scheme, gold),
          Expanded(child: _body(scheme, gold)),
          _tabBar(scheme, gold),
        ],
      ),
    );
  }

  Widget _categoryRow(ColorScheme scheme, Color gold) {
    return SizedBox(
      height: 46,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: <Widget>[
          for (final SukoonPremiumEmojiCategory category
              in SukoonEmojiRegistry.categories)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
              child: GestureDetector(
                onTap: () => setState(() => _category = category),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 38,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(SukoonRadius.sm),
                    color: _category == category
                        ? gold.withValues(alpha: 0.22)
                        : Colors.transparent,
                    border: Border.all(
                      color: _category == category
                          ? gold.withValues(alpha: 0.7)
                          : Colors.transparent,
                    ),
                  ),
                  child: Center(
                    child: SukoonEmojiImage(
                      emoji: SukoonEmojiRegistry.bySlug(
                        category.representativeSlug,
                      )!,
                      size: 24,
                      animated: false,
                    ),
                  ),
                ),
              ),
            ),
          const SizedBox(width: 6),
          _toneSelector(scheme, gold),
        ],
      ),
    );
  }

  Widget _toneSelector(ColorScheme scheme, Color gold) {
    final SukoonEmoji hand = SukoonEmojiRegistry.bySlug('waving_hand')!;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        for (final SukoonSkinTone tone in SukoonSkinTone.values)
          GestureDetector(
            onTap: () {
              setState(() => _tone = tone);
              widget.onSkinToneChanged?.call(tone);
            },
            child: Container(
              width: 34,
              margin: const EdgeInsets.symmetric(horizontal: 1, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(SukoonRadius.sm),
                color: _tone == tone
                    ? gold.withValues(alpha: 0.22)
                    : Colors.transparent,
                border: Border.all(
                  color: _tone == tone
                      ? gold.withValues(alpha: 0.7)
                      : scheme.outlineVariant.withValues(alpha: 0.5),
                ),
              ),
              child: Center(
                child: SukoonEmojiImage(
                  emoji: hand,
                  size: 20,
                  animated: false,
                  skinTone: tone,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _tabBar(ColorScheme scheme, Color gold) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 12),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(SukoonRadius.pill),
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.65),
      ),
      child: Row(
        children: <Widget>[
          for (final SukoonEmojiPickerTab tab in SukoonEmojiPickerTab.values)
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _tab = tab),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(SukoonRadius.pill),
                    color: _tab == tab
                        ? gold.withValues(alpha: 0.28)
                        : Colors.transparent,
                  ),
                  child: Text(
                    widget.arabic ? tab.arabicLabel : tab.englishLabel,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: _tab == tab
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _body(ColorScheme scheme, Color gold) {
    return switch (_tab) {
      SukoonEmojiPickerTab.emoji => _emojiGrid(scheme),
      SukoonEmojiPickerTab.animated => _animatedGrid(scheme),
      SukoonEmojiPickerTab.stickers => _stickerGrid(scheme, gold),
    };
  }

  Widget _grid(List<Widget> children, {int? columns}) {
    return GridView.count(
      crossAxisCount: columns ?? widget.columns,
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
      mainAxisSpacing: 2,
      crossAxisSpacing: 2,
      children: children,
    );
  }

  Widget _emojiCell(SukoonEmoji emoji, {bool animated = false}) {
    return Semantics(
      button: true,
      label: emoji.arabicName,
      child: GestureDetector(
        onTap: () => _pick(emoji),
        child: Center(
          child: SukoonEmojiImage(
            emoji: emoji,
            size: 34,
            animated: animated,
            skinTone: _tone,
          ),
        ),
      ),
    );
  }

  Widget _emojiGrid(ColorScheme scheme) {
    if (_query.isNotEmpty) {
      final List<SukoonEmoji> results = SukoonEmojiRegistry.search(_query);
      if (results.isEmpty) {
        return Center(
          child: Text(
            widget.arabic ? 'لا نتائج لـ «$_query»' : 'No results',
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        );
      }
      return _grid(<Widget>[
        for (final SukoonEmoji e in results) _emojiCell(e),
      ]);
    }
    final List<SukoonEmoji> items = SukoonEmojiRegistry.byCategory(_category);
    return CustomScrollView(
      slivers: <Widget>[
        if (_recent.isNotEmpty &&
            _category == SukoonPremiumEmojiCategory.smileys) ...<Widget>[
          SliverToBoxAdapter(child: _sectionTitle(scheme, 'الأخيرة', 'Recent')),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            sliver: SliverGrid.count(
              crossAxisCount: widget.columns,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
              children: <Widget>[
                for (final SukoonEmoji e in _recent) _emojiCell(e),
              ],
            ),
          ),
        ],
        SliverToBoxAdapter(
          child: _sectionTitle(
            scheme,
            _category.arabicLabel,
            _category.englishLabel,
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          sliver: SliverGrid.count(
            crossAxisCount: widget.columns,
            mainAxisSpacing: 2,
            crossAxisSpacing: 2,
            children: <Widget>[
              for (final SukoonEmoji e in items) _emojiCell(e),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sectionTitle(ColorScheme scheme, String arabic, String english) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
      child: Text(
        widget.arabic ? arabic : english,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: scheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _animatedGrid(ColorScheme scheme) {
    final List<SukoonEmoji> items = _query.isEmpty
        ? SukoonEmojiRegistry.animated
        : SukoonEmojiRegistry.search(_query)
              .where((SukoonEmoji e) => e.hasAnimation)
              .toList();
    return _grid(<Widget>[
      for (final SukoonEmoji e in items) _emojiCell(e, animated: true),
    ], columns: 5);
  }

  Widget _stickerGrid(ColorScheme scheme, Color gold) {
    final List<SukoonStickerPack> packs = _packs;
    if (packs.isEmpty) {
      return Center(
        child: Text(
          widget.arabic ? 'لا حزم ملصقات بعد' : 'No sticker packs yet',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      );
    }
    final SukoonStickerPack pack = packs[_packIndex.clamp(0, packs.length - 1)];
    return Column(
      children: <Widget>[
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            children: <Widget>[
              for (int i = 0; i < packs.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: GestureDetector(
                    onTap: () => setState(() => _packIndex = i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(SukoonRadius.pill),
                        color: i == _packIndex
                            ? gold.withValues(alpha: 0.24)
                            : scheme.surfaceContainerHighest.withValues(
                                alpha: 0.55,
                              ),
                        border: Border.all(
                          color: i == _packIndex
                              ? gold.withValues(alpha: 0.7)
                              : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          if (packs[i].effectiveCover != null)
                            packs[i].effectiveCover!.buildImage(size: 26),
                          const SizedBox(width: 6),
                          Text(
                            widget.arabic ? packs[i].arabicName : packs[i].name,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: i == _packIndex
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: scheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: _grid(<Widget>[
            for (final SukoonSticker sticker in pack.stickers)
              Semantics(
                button: true,
                label: sticker.label ?? sticker.emojiUnicode ?? 'ملصق',
                child: GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    widget.onStickerPick?.call(sticker);
                  },
                  child: Center(child: sticker.buildImage(size: 64)),
                ),
              ),
          ], columns: 4),
        ),
      ],
    );
  }
}

/// يفتح منتقي الإيموجي كورقة سفلية داكنة/ذهبية ويعيد المختار.
/// Opens the emoji picker as a dark/gold bottom sheet.
Future<SukoonEmoji?> showSukoonEmojiPicker(
  BuildContext context, {
  ValueChanged<SukoonSticker>? onStickerPick,
  List<SukoonStickerPack>? stickerPacks,
  List<SukoonEmoji> recent = const <SukoonEmoji>[],
  ValueChanged<List<SukoonEmoji>>? onRecentChanged,
  SukoonSkinTone initialSkinTone = SukoonSkinTone.standard,
  ValueChanged<SukoonSkinTone>? onSkinToneChanged,
  bool arabic = true,
}) {
  return showModalBottomSheet<SukoonEmoji>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadiusDirectional.vertical(
        top: Radius.circular(SukoonRadius.xl),
      ),
    ),
    builder: (BuildContext sheetContext) => SafeArea(
      child: SukoonEmojiPicker(
        onPick: (SukoonEmoji emoji) => Navigator.of(sheetContext).pop(emoji),
        onStickerPick: onStickerPick == null
            ? null
            : (SukoonSticker sticker) {
                onStickerPick(sticker);
                Navigator.of(sheetContext).pop();
              },
        stickerPacks: stickerPacks,
        recent: recent,
        onRecentChanged: onRecentChanged,
        initialSkinTone: initialSkinTone,
        onSkinToneChanged: onSkinToneChanged,
        arabic: arabic,
      ),
    ),
  );
}

/// زر إيموجي لمحرر الرسائل: يفتح المنتقي ويعيد المختار عبر [onPick].
/// Composer emoji button: opens the picker, reports via [onPick].
class SukoonEmojiButton extends StatelessWidget {
  /// ينشئ زر إيموجي.
  /// Creates an emoji button.
  const SukoonEmojiButton({
    super.key,
    required this.onPick,
    this.onStickerPick,
    this.stickerPacks,
    this.recent = const <SukoonEmoji>[],
    this.onRecentChanged,
    this.size = 42,
    this.arabic = true,
  });

  /// عند اختيار إيموجي.
  final ValueChanged<SukoonEmoji> onPick;

  /// عند اختيار ملصق.
  final ValueChanged<SukoonSticker>? onStickerPick;

  /// حزم ملصقات إضافية/مستوردة.
  /// Extra/imported sticker packs.
  final List<SukoonStickerPack>? stickerPacks;

  /// المستخدمات أخيرة.
  final List<SukoonEmoji> recent;

  /// عند تغيّر المستخدمات أخيرة.
  final ValueChanged<List<SukoonEmoji>>? onRecentChanged;

  /// حجم الزر.
  /// Button size.
  final double size;

  /// واجهة عربية.
  final bool arabic;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool dark = scheme.brightness == Brightness.dark;
    final Color gold = dark ? SukoonColors.darkSeed : SukoonColors.lightSeed;
    return Semantics(
      button: true,
      label: arabic ? 'الرموز التعبيرية' : 'Emoji',
      child: GestureDetector(
        onTap: () async {
          final SukoonEmoji? picked = await showSukoonEmojiPicker(
            context,
            onStickerPick: onStickerPick,
            stickerPacks: stickerPacks,
            recent: recent,
            onRecentChanged: onRecentChanged,
            arabic: arabic,
          );
          if (picked != null) {
            onPick(picked);
          }
        },
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
            border: Border.all(color: gold.withValues(alpha: 0.45)),
          ),
          child: Icon(
            Icons.emoji_emotions_outlined,
            size: size * 0.55,
            color: gold,
          ),
        ),
      ),
    );
  }
}
