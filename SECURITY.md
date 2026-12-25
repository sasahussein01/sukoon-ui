# سياسة الأمان — Security Policy

## الإصدارات المدعومة — Supported versions

| الإصدار | مدعوم |
|---|---|
| أحدث إصدار رئيسي (12.x) | ✅ |
| الإصدار الرئيسي السابق | ⚠️ إصلاحات حرجة فقط |
| أقدم من ذلك | ❌ |

## الإبلاغ عن ثغرة — Reporting a vulnerability

**لا تفتح Issue علنيًا لثغرة أمنية.** استخدم الإبلاغ الخاص:
GitHub → Security → *Report a vulnerability*
(https://github.com/sasahussein01/sukoon-ui/security/advisories/new)

اذكر: وصف الثغرة، خطوات إعادة الإنتاج، الأثر المحتمل، والإصدار المتأثر.
نرد عادة خلال ٧ أيام، وننشر إصلاحًا وإشعارًا (advisory) بعد التحقق، مع
شكر المُبلِّغ إن رغب.

Please do **not** open a public issue for a vulnerability. Use GitHub's
private vulnerability reporting (link above). We aim to acknowledge
within 7 days.

## نطاق الأمان — Scope notes

- Sukoon UI مكتبة واجهات؛ لا تخزّن أسرارًا ولا ترسل بيانات بنفسها.
  حزم المحوّلات (data/backend/device/media) تصل بخدمات يختارها التطبيق
  المضيف — مسؤولية المفاتيح والتوكنات على التطبيق (راجع قائمة OWASP
  في [docs/PROFESSIONAL.md](docs/PROFESSIONAL.md)).
- لا تُضمِّن مفاتيح API أو توكنات في Issues أو PRs أو لقطات الشاشة.
- التبعيات تُحدَّث أسبوعيًا عبر Dependabot؛ ثغرات التبعيات تُعالج
  كإصدار patch عند الحاجة.
