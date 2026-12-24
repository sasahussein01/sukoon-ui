#!/usr/bin/env python3
# Copyright 2026 The Sukoon UI Authors. All rights reserved.
# Use of this source code is governed by a BSD-style license that can be
# found in the LICENSE file.
#
# مولّد أصول الإيموجي البريميوم — ينسخ مجموعة مختارة من Microsoft
# Fluent Emoji (رخصة MIT، © Microsoft Corporation) ويصغّرها إلى
# 128px، ويولّد نسخ APNG متحركة (نبض/اهتزاز) لأهم الرموز، ثم يكتب
# سجل Dart + بيانات الويب.
# Premium emoji asset generator: copies a curated set from Microsoft
# Fluent Emoji (MIT, (c) Microsoft Corporation), downscales to 128px,
# synthesizes looping APNG variants (pulse/wiggle/bounce) for hero
# emoji, and emits the Dart registry + web data.
#
# Usage:
#   git clone --depth 1 --filter=blob:none --sparse \
#     https://github.com/microsoft/fluentui-emoji.git /tmp/fluentui-emoji
#   (cd /tmp/fluentui-emoji && git sparse-checkout set --skip-checks assets)
#   python3 tool/generate_emoji_assets.py /tmp/fluentui-emoji
#
# Outputs: assets/emoji/*.png (+ *_anim.png APNG, *_light/_medium/_dark
# skin-tone variants), lib/src/sukoon/v11/sukoon_emoji_data.dart,
# packages/sukoon-web/assets/emoji/*.png (subset) and
# packages/sukoon-web/src/emoji/emoji-data.ts.
# The MIT license text ships in assets/emoji/LICENSE-FluentEmoji.txt.

import json
import math
import os
import re
import shutil
import sys

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = sys.argv[1] if len(sys.argv) > 1 else "/tmp/fluentui-emoji"
ASSETS_SRC = os.path.join(SRC, "assets")
OUT = os.path.join(ROOT, "assets", "emoji")
WEB_OUT = os.path.join(ROOT, "packages", "sukoon-web", "assets", "emoji")

# (Fluent folder name, category, Arabic name)
# Categories: smileys, people, animals, food, travel, activities,
# objects, symbols, flags.
ENTRIES = [
    # --- الوجوه والمشاعر / Smileys & emotion ---
    ("Grinning face", "smileys", "وجه مبتسم بشدة"),
    ("Grinning face with smiling eyes", "smileys", "وجه مبتسم بعيون ضاحكة"),
    ("Grinning face with sweat", "smileys", "وجه مبتسم مع عرق"),
    ("Rolling on the floor laughing", "smileys", "ضحك على الأرض"),
    ("Face with tears of joy", "smileys", "وجه بدموع الفرح"),
    ("Upside-down face", "smileys", "وجه مقلوب"),
    ("Winking face", "smileys", "وجه يغمز"),
    ("Smiling face with smiling eyes", "smileys", "وجه مبتسم بعيون سعيدة"),
    ("Smiling face with halo", "smileys", "وجه ملائكي بهالة"),
    ("Smiling face with hearts", "smileys", "وجه محاط بالقلوب"),
    ("Smiling face with heart-eyes", "smileys", "وجه بعيون قلبية"),
    ("Star-struck", "smileys", "وجه منبهر بالنجوم"),
    ("Face blowing a kiss", "smileys", "وجه يرسل قبلة"),
    ("Face savoring food", "smileys", "وجه يستمتع بالطعام"),
    ("Face with tongue", "smileys", "وجه بلسان خارج"),
    ("Winking face with tongue", "smileys", "غمزة مع لسان"),
    ("Zany face", "smileys", "وجه مجنون مرح"),
    ("Money-mouth face", "smileys", "وجه بفم مال"),
    ("Hugging face", "smileys", "وجه بحضن مفتوح"),
    ("Face with hand over mouth", "smileys", "وجه يغطي فمه بيده"),
    ("Shushing face", "smileys", "وجه يطلب الهدوء"),
    ("Thinking face", "smileys", "وجه يفكر"),
    ("Zipper-mouth face", "smileys", "وجه بسحّاب على فمه"),
    ("Face with raised eyebrow", "smileys", "وجه بحاجب مرفوع"),
    ("Smirking face", "smileys", "وجه بابتسامة جانبية"),
    ("Unamused face", "smileys", "وجه غير معجب"),
    ("Face with rolling eyes", "smileys", "وجه يدير عينيه"),
    ("Sleeping face", "smileys", "وجه نائم"),
    ("Face with medical mask", "smileys", "وجه بكمامة طبية"),
    ("Nauseated face", "smileys", "وجه يشعر بالغثيان"),
    ("Sneezing face", "smileys", "وجه يعطس"),
    ("Hot face", "smileys", "وجه حار"),
    ("Cold face", "smileys", "وجه بارد متجمد"),
    ("Knocked-out face", "smileys", "وجه بعيون متقاطعة"),
    ("Exploding head", "smileys", "رأس ينفجر دهشة"),
    ("Cowboy hat face", "smileys", "وجه بقبعة رعاة البقر"),
    ("Partying face", "smileys", "وجه يحتفل"),
    ("Smiling face with sunglasses", "smileys", "وجه بنظارة شمسية"),
    ("Nerd face", "smileys", "وجه مهووس بالعلم"),
    ("Face with open mouth", "smileys", "وجه بفم مفتوح دهشة"),
    ("Flushed face", "smileys", "وجه محمرّ خجلًا"),
    ("Pleading face", "smileys", "وجه متوسل"),
    ("Face holding back tears", "smileys", "وجه يحبس الدموع"),
    ("Anxious face with sweat", "smileys", "وجه قلق مع عرق"),
    ("Crying face", "smileys", "وجه يبكي"),
    ("Loudly crying face", "smileys", "وجه يبكي بشدة"),
    ("Face screaming in fear", "smileys", "وجه يصرخ خوفًا"),
    ("Disappointed face", "smileys", "وجه خائب الأمل"),
    ("Weary face", "smileys", "وجه منهك"),
    ("Yawning face", "smileys", "وجه يتثاءب"),
    ("Face with steam from nose", "smileys", "وجه غاضب يخرج بخارًا"),
    ("Pouting face", "smileys", "وجه غاضب جدًا"),
    ("Angry face", "smileys", "وجه غاضب"),
    ("Face with symbols on mouth", "smileys", "وجه يشتم"),
    ("Smiling face with horns", "smileys", "وجه مبتسم بقرون"),
    ("Angry face with horns", "smileys", "وجه غاضب بقرون"),
    ("Skull", "smileys", "جمجمة"),
    ("Ghost", "smileys", "شبح"),
    ("Alien", "smileys", "كائن فضائي"),
    ("Robot", "smileys", "روبوت"),
    ("Cat with tears of joy", "smileys", "قط بدموع الفرح"),
    ("Smiling cat with heart-eyes", "smileys", "قط بعيون قلبية"),
    ("Crying cat", "smileys", "قط يبكي"),
    ("See-no-evil monkey", "smileys", "قرد لا أرى شرًا"),
    ("Hear-no-evil monkey", "smileys", "قرد لا أسمع شرًا"),
    ("Speak-no-evil monkey", "smileys", "قرد لا أتكلم شرًا"),
    ("Red heart", "smileys", "قلب أحمر"),
    ("Yellow heart", "smileys", "قلب أصفر"),
    ("Green heart", "smileys", "قلب أخضر"),
    ("Blue heart", "smileys", "قلب أزرق"),
    ("Purple heart", "smileys", "قلب بنفسجي"),
    ("Black heart", "smileys", "قلب أسود"),
    ("White heart", "smileys", "قلب أبيض"),
    ("Pink heart", "smileys", "قلب وردي"),
    ("Broken heart", "smileys", "قلب مكسور"),
    ("Heart on fire", "smileys", "قلب مشتعل"),
    ("Two hearts", "smileys", "قلبان"),
    ("Beating heart", "smileys", "قلب ينبض"),
    ("Sparkling heart", "smileys", "قلب متلألئ"),
    ("Heart with arrow", "smileys", "سهم الحب"),
    ("Kiss mark", "smileys", "علامة قبلة"),
    ("Hundred points", "smileys", "مئة نقطة"),
    ("Collision", "smileys", "انفجار تصادم"),
    ("Dizzy", "smileys", "نجوم الدوار"),
    ("Sweat droplets", "smileys", "قطرات عرق"),
    ("Dashing away", "smileys", "انطلاق سريع"),
    ("Speech balloon", "smileys", "فقاعة كلام"),
    ("Zzz", "smileys", "رمز النوم"),
    # --- الأشخاص والأيدي / People & body ---
    ("Waving hand", "people", "يد تلوّح"),
    ("Raised hand", "people", "يد مرفوعة"),
    ("Ok hand", "people", "يد تمام"),
    ("Pinched fingers", "people", "أصابع مضمومة"),
    ("Victory hand", "people", "يد النصر"),
    ("Crossed fingers", "people", "أصابع متقاطعة للحظ"),
    ("Hand with index finger and thumb crossed", "people", "قلب بالأصابع"),
    ("Love-you gesture", "people", "إشارة أحبك"),
    ("Sign of the horns", "people", "إشارة القرون"),
    ("Call me hand", "people", "اتصل بي"),
    ("Backhand index pointing left", "people", "إشارة لليسار"),
    ("Backhand index pointing right", "people", "إشارة لليمين"),
    ("Backhand index pointing up", "people", "إشارة لأعلى"),
    ("Backhand index pointing down", "people", "إشارة لأسفل"),
    ("Index pointing up", "people", "سبابة لأعلى"),
    ("Index pointing at the viewer", "people", "سبابة تشير إليك"),
    ("Middle finger", "people", "الإصبع الأوسط"),
    ("Raised fist", "people", "قبضة مرفوعة"),
    ("Oncoming fist", "people", "قبضة قادمة"),
    ("Clapping hands", "people", "تصفيق"),
    ("Raising hands", "people", "رفع اليدين احتفالًا"),
    ("Heart hands", "people", "يدان على شكل قلب"),
    ("Open hands", "people", "يدان مفتوحتان"),
    ("Handshake", "people", "مصافحة"),
    ("Folded hands", "people", "يدان للدعاء والشكر"),
    ("Flexed biceps", "people", "عضلة ذراع قوية"),
    ("Thumbs up", "people", "إعجاب"),
    ("Thumbs down", "people", "عدم إعجاب"),
    ("Brain", "people", "دماغ"),
    ("Eyes", "people", "عينان"),
    ("Eye", "people", "عين"),
    ("Baby", "people", "رضيع"),
    ("Boy", "people", "ولد"),
    ("Girl", "people", "بنت"),
    ("Person", "people", "شخص"),
    ("Man", "people", "رجل"),
    ("Woman", "people", "امرأة"),
    ("Person beard", "people", "شخص بلحية"),
    ("Police officer", "people", "ضابط شرطة"),
    ("Ninja", "people", "نينجا"),
    ("Prince", "people", "أمير"),
    ("Princess", "people", "أميرة"),
    ("Person wearing turban", "people", "شخص بعمامة"),
    ("Woman with headscarf", "people", "امرأة بحجاب"),
    ("Person superhero", "people", "بطل خارق"),
    ("Person mage", "people", "ساحر"),
    ("Person genie", "people", "جني"),
    ("Person shrugging", "people", "شخص يهز كتفيه"),
    ("Person facepalming", "people", "شخص يضع يده على وجهه"),
    ("Person running", "people", "شخص يركض"),
    ("Person walking", "people", "شخص يمشي"),
    ("Woman dancing", "people", "امرأة ترقص"),
    # --- الحيوانات والطبيعة / Animals & nature ---
    ("Monkey face", "animals", "وجه قرد"),
    ("Dog face", "animals", "وجه كلب"),
    ("Dog", "animals", "كلب"),
    ("Fox", "animals", "ثعلب"),
    ("Cat face", "animals", "وجه قط"),
    ("Cat", "animals", "قط"),
    ("Lion", "animals", "أسد"),
    ("Tiger face", "animals", "وجه نمر"),
    ("Horse face", "animals", "وجه حصان"),
    ("Unicorn", "animals", "وحيد القرن"),
    ("Cow face", "animals", "وجه بقرة"),
    ("Camel", "animals", "جمل"),
    ("Elephant", "animals", "فيل"),
    ("Hamster", "animals", "هامستر"),
    ("Rabbit face", "animals", "وجه أرنب"),
    ("Bear", "animals", "دب"),
    ("Koala", "animals", "كوالا"),
    ("Panda", "animals", "باندا"),
    ("Baby chick", "animals", "كتكوت صغير"),
    ("Penguin", "animals", "بطريق"),
    ("Eagle", "animals", "نسر"),
    ("Parrot", "animals", "ببغاء"),
    ("Dragon face", "animals", "وجه تنين"),
    ("Spouting whale", "animals", "حوت ينفث الماء"),
    ("Shark", "animals", "قرش"),
    ("Octopus", "animals", "أخطبوط"),
    ("Snail", "animals", "حلزون"),
    ("Butterfly", "animals", "فراشة"),
    ("Spider", "animals", "عنكبوت"),
    ("Rose", "animals", "وردة"),
    ("Potted plant", "animals", "نبتة في أصيص"),
    ("Evergreen tree", "animals", "شجرة دائمة الخضرة"),
    ("Deciduous tree", "animals", "شجرة"),
    ("Palm tree", "animals", "نخلة"),
    ("Four leaf clover", "animals", "برسيم رباعي للحظ"),
    ("Leaf fluttering in wind", "animals", "ورقة ترفرف في الريح"),
    # --- الطعام والشراب / Food & drink ---
    ("Grapes", "food", "عنب"),
    ("Watermelon", "food", "بطيخ"),
    ("Lemon", "food", "ليمون"),
    ("Banana", "food", "موز"),
    ("Pineapple", "food", "أناناس"),
    ("Red apple", "food", "تفاحة حمراء"),
    ("Cherries", "food", "كرز"),
    ("Strawberry", "food", "فراولة"),
    ("Carrot", "food", "جزر"),
    ("Hot pepper", "food", "فلفل حار"),
    ("Bread", "food", "خبز"),
    ("Hamburger", "food", "برجر"),
    ("French fries", "food", "بطاطس مقلية"),
    ("Pizza", "food", "بيتزا"),
    ("Hot dog", "food", "هوت دوج"),
    ("Falafel", "food", "فلافل"),
    ("Cooking", "food", "طبخ بيضة"),
    ("Steaming bowl", "food", "وعاء نودلز ساخن"),
    ("Sushi", "food", "سوشي"),
    ("Ice cream", "food", "آيس كريم"),
    ("Birthday cake", "food", "كعكة عيد ميلاد"),
    ("Shortcake", "food", "كعكة فراولة"),
    ("Chocolate bar", "food", "لوح شوكولاتة"),
    ("Hot beverage", "food", "مشروب ساخن قهوة"),
    ("Clinking beer mugs", "food", "كوبا بيرة يتصادمان"),
    ("Bottle with popping cork", "food", "زجاجة احتفال"),
    ("Fork and knife with plate", "food", "طبق وشوكة وسكين"),
    # --- السفر والأماكن / Travel & places ---
    ("Globe showing europe-africa", "travel", "كرة أرضية أوروبا وأفريقيا"),
    ("World map", "travel", "خريطة العالم"),
    ("Compass", "travel", "بوصلة"),
    ("Mountain", "travel", "جبل"),
    ("Beach with umbrella", "travel", "شاطئ بمظلة"),
    ("Desert", "travel", "صحراء"),
    ("House", "travel", "منزل"),
    ("Office building", "travel", "مبنى مكاتب"),
    ("Hospital", "travel", "مستشفى"),
    ("Bank", "travel", "بنك"),
    ("Hotel", "travel", "فندق"),
    ("Mosque", "travel", "مسجد"),
    ("Kaaba", "travel", "الكعبة"),
    ("Night with stars", "travel", "ليل بالنجوم"),
    ("Cityscape", "travel", "أفق مدينة"),
    ("Sunrise", "travel", "شروق الشمس"),
    ("Sunset", "travel", "غروب الشمس"),
    ("Ferris wheel", "travel", "عجلة ملاهي"),
    ("Bus", "travel", "حافلة"),
    ("Taxi", "travel", "تاكسي"),
    ("Automobile", "travel", "سيارة"),
    ("Motorcycle", "travel", "دراجة نارية"),
    ("Bicycle", "travel", "دراجة"),
    ("Airplane", "travel", "طائرة"),
    ("Rocket", "travel", "صاروخ"),
    ("Ship", "travel", "سفينة"),
    ("Sun", "travel", "شمس"),
    ("Full moon", "travel", "قمر مكتمل"),
    ("Crescent moon", "travel", "هلال"),
    ("Star", "travel", "نجمة"),
    ("Glowing star", "travel", "نجمة متوهجة"),
    ("Shooting star", "travel", "شهاب"),
    ("Cloud", "travel", "سحابة"),
    ("Rainbow", "travel", "قوس قزح"),
    ("High voltage", "travel", "برق عالي الجهد"),
    ("Snowflake", "travel", "ندفة ثلج"),
    ("Fire", "travel", "نار"),
    ("Droplet", "travel", "قطرة ماء"),
    ("Water wave", "travel", "موجة ماء"),
    # --- الأنشطة / Activities ---
    ("Christmas tree", "activities", "شجرة عيد الميلاد"),
    ("Fireworks", "activities", "ألعاب نارية"),
    ("Sparkles", "activities", "بريق"),
    ("Balloon", "activities", "بالون"),
    ("Party popper", "activities", "مدفع قصاصات الحفلة"),
    ("Confetti ball", "activities", "كرة قصاصات"),
    ("Wrapped gift", "activities", "هدية مغلفة"),
    ("Ticket", "activities", "تذكرة"),
    ("Trophy", "activities", "كأس بطولة"),
    ("Sports medal", "activities", "ميدالية رياضية"),
    ("1st place medal", "activities", "ميدالية المركز الأول"),
    ("Soccer ball", "activities", "كرة قدم"),
    ("Basketball", "activities", "كرة سلة"),
    ("Tennis", "activities", "تنس"),
    ("Boxing glove", "activities", "قفاز ملاكمة"),
    ("Bullseye", "activities", "هدف"),
    ("Crystal ball", "activities", "كرة بلورية"),
    ("Magic wand", "activities", "عصا سحرية"),
    ("Video game", "activities", "لعبة فيديو"),
    ("Game die", "activities", "نرد"),
    ("Teddy bear", "activities", "دب لعبة"),
    ("Artist palette", "activities", "لوحة ألوان فنان"),
    # --- الأشياء / Objects ---
    ("Sunglasses", "objects", "نظارة شمسية"),
    ("T-shirt", "objects", "تيشيرت"),
    ("Dress", "objects", "فستان"),
    ("Handbag", "objects", "حقيبة يد"),
    ("Backpack", "objects", "حقيبة ظهر"),
    ("Crown", "objects", "تاج"),
    ("Graduation cap", "objects", "قبعة تخرج"),
    ("Prayer beads", "objects", "مسبحة"),
    ("Ring", "objects", "خاتم"),
    ("Gem stone", "objects", "حجر كريم"),
    ("Bell", "objects", "جرس"),
    ("Musical notes", "objects", "نغمات موسيقية"),
    ("Headphone", "objects", "سماعات رأس"),
    ("Guitar", "objects", "جيتار"),
    ("Mobile phone", "objects", "هاتف محمول"),
    ("Telephone", "objects", "هاتف"),
    ("Battery", "objects", "بطارية"),
    ("Laptop", "objects", "لابتوب"),
    ("Television", "objects", "تلفاز"),
    ("Camera", "objects", "كاميرا"),
    ("Light bulb", "objects", "مصباح فكرة"),
    ("Open book", "objects", "كتاب مفتوح"),
    ("Money bag", "objects", "كيس مال"),
    ("Dollar banknote", "objects", "ورقة دولار"),
    ("Money with wings", "objects", "مال بأجنحة"),
    ("Credit card", "objects", "بطاقة ائتمان"),
    ("Envelope", "objects", "ظرف"),
    ("Pencil", "objects", "قلم رصاص"),
    ("Memo", "objects", "مذكرة"),
    ("Calendar", "objects", "تقويم"),
    ("Chart increasing", "objects", "رسم بياني متزايد"),
    ("Scissors", "objects", "مقص"),
    ("Locked", "objects", "قفل مغلق"),
    ("Key", "objects", "مفتاح"),
    ("Gear", "objects", "ترس"),
    ("Link", "objects", "رابط"),
    ("Pill", "objects", "حبة دواء"),
    ("Shopping cart", "objects", "عربة تسوق"),
    # --- الرموز / Symbols ---
    ("Warning", "symbols", "تحذير"),
    ("No entry", "symbols", "ممنوع الدخول"),
    ("Prohibited", "symbols", "محظور"),
    ("Up arrow", "symbols", "سهم لأعلى"),
    ("Right arrow", "symbols", "سهم لليمين"),
    ("Down arrow", "symbols", "سهم لأسفل"),
    ("Left arrow", "symbols", "سهم لليسار"),
    ("Star and crescent", "symbols", "نجمة وهلال"),
    ("Peace symbol", "symbols", "رمز السلام"),
    ("Play button", "symbols", "زر تشغيل"),
    ("Pause button", "symbols", "زر إيقاف مؤقت"),
    ("Plus", "symbols", "علامة زائد"),
    ("Minus", "symbols", "علامة ناقص"),
    ("Red question mark", "symbols", "علامة استفهام حمراء"),
    ("Red exclamation mark", "symbols", "علامة تعجب حمراء"),
    ("Heavy dollar sign", "symbols", "علامة دولار"),
    ("Recycling symbol", "symbols", "رمز إعادة التدوير"),
    ("Check mark button", "symbols", "زر علامة صح"),
    ("Cross mark", "symbols", "علامة خطأ"),
    ("Information", "symbols", "معلومات"),
    ("Ok button", "symbols", "زر موافق"),
    ("Red circle", "symbols", "دائرة حمراء"),
    ("Green circle", "symbols", "دائرة خضراء"),
    ("Blue circle", "symbols", "دائرة زرقاء"),
    # --- الأعلام / Flags (Fluent ships no country flags) ---
    ("Chequered flag", "flags", "علم السباق"),
    ("Triangular flag", "flags", "علم مثلث"),
    ("Crossed flags", "flags", "علمان متقاطعان"),
    ("Black flag", "flags", "علم أسود"),
    ("White flag", "flags", "علم أبيض"),
    ("Rainbow flag", "flags", "علم قوس قزح"),
    ("Transgender flag", "flags", "علم المتحولين"),
    ("Pirate flag", "flags", "علم القراصنة"),
]

DISPLAY = {"Globe showing europe-africa": "Globe showing Europe-Africa",
           "Ok hand": "OK hand"}

# Hero emoji that also get a synthesized looping APNG variant.
ANIMATED = {
    "Fire": "pulse",
    "Red heart": "pulse",
    "Heart on fire": "pulse",
    "Face with tears of joy": "bounce",
    "Rolling on the floor laughing": "wiggle",
    "Partying face": "bounce",
    "Smiling face with heart-eyes": "pulse",
    "Sparkles": "pulse",
    "Star-struck": "wiggle",
    "Thumbs up": "bounce",
    "Clapping hands": "wiggle",
    "Rocket": "bounce",
    "Glowing star": "pulse",
    "Beating heart": "pulse",
    "Sparkling heart": "pulse",
    "Exploding head": "wiggle",
    "Waving hand": "wiggle",
    "Folded hands": "pulse",
    "Crown": "pulse",
    "Trophy": "bounce",
    "Party popper": "wiggle",
    "Confetti ball": "bounce",
    "Hundred points": "pulse",
    "Collision": "pulse",
}

# Skin-tone variants copied (96px) when the Fluent folder provides them.
TONES = [("Light", "light"), ("Medium", "medium"), ("Dark", "dark")]

# Web subset: first N entries per category (keeps the web package light).
WEB_PER_CATEGORY = {
    "smileys": 40, "people": 20, "animals": 16, "food": 14,
    "travel": 14, "activities": 10, "objects": 14, "symbols": 10,
    "flags": 8,
}


def slugify(name):
    return re.sub(r"[^a-z0-9]+", "_", name.lower()).strip("_")


def find_3d(folder, tone=None):
    base = os.path.join(ASSETS_SRC, folder)
    candidates = []
    if tone:
        candidates.append(os.path.join(base, tone, "3D"))
    candidates.append(os.path.join(base, "Default", "3D"))
    candidates.append(os.path.join(base, "3D"))
    for d in candidates:
        if os.path.isdir(d):
            pngs = sorted(f for f in os.listdir(d) if f.endswith(".png"))
            if pngs:
                return os.path.join(d, pngs[0])
    return None


def save_resized(src, dst, size):
    im = Image.open(src).convert("RGBA")
    if im.size != (size, size):
        im = im.resize((size, size), Image.LANCZOS)
    im.save(dst, format="PNG", optimize=True)
    return im


def save_apng(im, dst, kind):
    """Synthesize a seamless 10-frame looping APNG from the static art."""
    frames = []
    n = 10
    for i in range(n):
        t = i / n * 2 * math.pi
        if kind == "pulse":
            s, dy, rot = 1 + 0.09 * math.sin(t), 0, 0
        elif kind == "bounce":
            s, dy, rot = 1 - 0.04 * math.sin(t), int(-7 * abs(math.sin(t / 2))), 0
        else:  # wiggle
            s, dy, rot = 1.0, 0, 7 * math.sin(t)
        w = max(8, int(128 * s))
        f = im.resize((w, w), Image.LANCZOS)
        if rot:
            f = f.rotate(rot, resample=Image.BICUBIC, expand=False)
        canvas = Image.new("RGBA", (128, 128), (0, 0, 0, 0))
        canvas.alpha_composite(f, ((128 - w) // 2, (128 - w) // 2 + dy))
        frames.append(canvas)
    frames[0].save(dst, format="PNG", save_all=True,
                   append_images=frames[1:], duration=80, loop=0,
                   optimize=True)


def dart_str(s):
    return "'" + s.replace("\\", "\\\\").replace("'", "\\'").replace("$", "\\$") + "'"


def main():
    if not os.path.isdir(ASSETS_SRC):
        sys.exit(f"Fluent assets not found at {ASSETS_SRC}")
    for d in (OUT, WEB_OUT):
        if os.path.isdir(d):
            shutil.rmtree(d)
        os.makedirs(d)

    records, missing = [], []
    web_counts = {}
    for folder, category, arabic in ENTRIES:
        meta_path = os.path.join(ASSETS_SRC, folder, "metadata.json")
        src = find_3d(folder)
        if src is None or not os.path.isfile(meta_path):
            missing.append(folder)
            continue
        meta = json.load(open(meta_path, encoding="utf-8"))
        slug = slugify(folder)
        im = save_resized(src, os.path.join(OUT, slug + ".png"), 128)

        animated = None
        if folder in ANIMATED:
            save_apng(im, os.path.join(OUT, slug + "_anim.png"),
                      ANIMATED[folder])
            animated = f"assets/emoji/{slug}_anim.png"

        tones = {}
        for tone_dir, tone_key in TONES:
            tone_src = find_3d(folder, tone_dir)
            # Only when the folder really has per-tone subfolders.
            if tone_src and os.path.isdir(
                    os.path.join(ASSETS_SRC, folder, tone_dir)):
                save_resized(tone_src,
                             os.path.join(OUT, f"{slug}_{tone_key}.png"), 96)
                tones[tone_key] = f"assets/emoji/{slug}_{tone_key}.png"

        keywords = sorted(set(meta.get("keywords", []) +
                              folder.lower().split()))
        records.append({
            "slug": slug, "unicode": meta["glyph"],
            "name": DISPLAY.get(folder, folder),
            "arabic": arabic, "category": category,
            "asset": f"assets/emoji/{slug}.png", "animated": animated,
            "tones": tones, "keywords": keywords,
        })

        if web_counts.get(category, 0) < WEB_PER_CATEGORY.get(category, 0):
            web_counts[category] = web_counts.get(category, 0) + 1
            shutil.copy(os.path.join(OUT, slug + ".png"),
                        os.path.join(WEB_OUT, slug + ".png"))
            records[-1]["web"] = True

    # MIT license for the bundled Fluent Emoji artwork.
    lic = os.path.join(SRC, "LICENSE")
    if os.path.isfile(lic):
        shutil.copy(lic, os.path.join(OUT, "LICENSE-FluentEmoji.txt"))
        shutil.copy(lic, os.path.join(WEB_OUT, "LICENSE-FluentEmoji.txt"))

    write_dart(records)
    write_web(records)
    total = sum(os.path.getsize(os.path.join(OUT, f))
                for f in os.listdir(OUT))
    web_total = sum(os.path.getsize(os.path.join(WEB_OUT, f))
                    for f in os.listdir(WEB_OUT))
    print(f"emoji: {len(records)}  animated: "
          f"{sum(1 for r in records if r['animated'])}  "
          f"tone variants: {sum(len(r['tones']) for r in records)}")
    print(f"assets/emoji: {total / 1e6:.2f} MB   "
          f"web subset: {sum(web_counts.values())} files, "
          f"{web_total / 1e6:.2f} MB")
    if missing:
        print("MISSING folders:", missing)


def write_dart(records):
    path = os.path.join(ROOT, "lib", "src", "sukoon", "v11",
                        "sukoon_emoji_data.dart")
    lines = [
        "// Copyright 2026 The Sukoon UI Authors. All rights reserved.",
        "// Use of this source code is governed by a BSD-style license that can be",
        "// found in the LICENSE file.",
        "//",
        "// بيانات الإيموجي المولّدة — لا تحرّر يدويًا؛ أعد توليدها بـ",
        "// tool/generate_emoji_assets.py. الرسوم من Microsoft Fluent",
        "// Emoji (MIT) — انظر assets/emoji/LICENSE-FluentEmoji.txt.",
        "// GENERATED emoji registry data — do not edit by hand; rerun",
        "// tool/generate_emoji_assets.py. Artwork: Microsoft Fluent",
        "// Emoji (MIT), see assets/emoji/LICENSE-FluentEmoji.txt.",
        "",
        "import 'sukoon_emoji.dart';",
        "",
        "/// كل الإيموجي المدمجة (Fluent 3D) مرتبة حسب الفئة.",
        "/// All bundled emoji (Fluent 3D), grouped by category.",
        "const List<SukoonEmoji> sukoonBundledEmoji = <SukoonEmoji>[",
    ]
    for r in records:
        parts = [
            f"unicode: {dart_str(r['unicode'])}",
            f"slug: {dart_str(r['slug'])}",
            f"name: {dart_str(r['name'])}",
            f"arabicName: {dart_str(r['arabic'])}",
            f"category: SukoonPremiumEmojiCategory.{r['category']}",
            f"assetPath: {dart_str(r['asset'])}",
        ]
        if r["animated"]:
            parts.append(f"animatedAssetPath: {dart_str(r['animated'])}")
        if r["tones"]:
            tones = ", ".join(
                f"SukoonSkinTone.{k}: {dart_str(v)}"
                for k, v in r["tones"].items())
            parts.append(f"skinToneAssets: <SukoonSkinTone, String>{{{tones}}}")
        kw = ", ".join(dart_str(k) for k in r["keywords"])
        parts.append(f"keywords: <String>[{kw}]")
        lines.append("  SukoonEmoji(" + ", ".join(parts) + "),")
    lines.append("];")
    lines.append("")
    open(path, "w", encoding="utf-8").write("\n".join(lines))
    print("wrote", os.path.relpath(path, ROOT), len(lines), "lines")


def write_web(records):
    web = [r for r in records if r.get("web")]
    path = os.path.join(ROOT, "packages", "sukoon-web", "src", "emoji",
                        "emoji-data.ts")
    os.makedirs(os.path.dirname(path), exist_ok=True)
    data = [{
        "unicode": r["unicode"], "slug": r["slug"], "name": r["name"],
        "arabicName": r["arabic"], "category": r["category"],
        "file": r["slug"] + ".png", "keywords": r["keywords"],
    } for r in web]
    body = json.dumps(data, ensure_ascii=False, indent=1)
    text = (
        "/**\n"
        " * GENERATED by tool/generate_emoji_assets.py — do not edit.\n"
        " * Bundled emoji subset; artwork is Microsoft Fluent Emoji\n"
        " * (MIT, (c) Microsoft Corporation), see\n"
        " * assets/emoji/LICENSE-FluentEmoji.txt. Serve the PNG files\n"
        " * from assets/emoji/ and pass their base URL to EmojiPicker.\n"
        " */\n"
        "export interface SukoonEmojiData {\n"
        "  unicode: string;\n  slug: string;\n  name: string;\n"
        "  arabicName: string;\n  category: string;\n  file: string;\n"
        "  keywords: string[];\n}\n\n"
        f"export const SUKOON_EMOJI: SukoonEmojiData[] = {body};\n"
    )
    open(path, "w", encoding="utf-8").write(text)
    print("wrote", os.path.relpath(path, ROOT), f"({len(web)} emoji)")


if __name__ == "__main__":
    main()
