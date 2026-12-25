# قوالب تطوير — Dev templates (snippets, not dependencies)

مقتطفات جاهزة للنسخ إلى **تطبيقك** — ليست تبعيات في Sukoon ولا تُجمَّع
مع المكتبة، حتى يبقى core خفيفًا. انسخ الملف، أضف الـ dev_dependency
المذكورة في رأسه، وعدّل الأسماء.

| القالب | الغرض | dev_dependency |
|---|---|---|
| `device_preview_main.dart.txt` | معاينة أجهزة/اتجاهات/لغات أثناء التطوير | `device_preview: ^3.0.0` |
| `patrol_test.dart.txt` | اختبار تكامل على جهاز حقيقي (صلاحيات، إشعارات) | `patrol: ^4.12.0` |
| `golden_test.dart.txt` | اختبارات لقطات بصرية (فاتح/داكن/RTL) | — (flutter_test فقط) |

الإصدارات أعلاه هي الأحدث على pub.dev وقت كتابة القالب (v12) — تحقق
قبل التثبيت: https://pub.dev/packages/device_preview و
https://pub.dev/packages/patrol
