# نماذج من مخطط — Schema Forms

نموذج كامل متعدد الخطوات من تعريف واحد، بتحقق عربي ونجاح عبر الجزيرة.

```dart
const schema = SukoonFormSchema(
  title: 'إنشاء حساب',
  fields: [
    SukoonFormField(id: 'name', label: 'الاسم الكامل',
        required: true, step: 1),
    SukoonFormField(id: 'email', label: 'البريد الإلكتروني',
        type: SukoonFieldType.email, required: true, step: 1),
    SukoonFormField(id: 'plan', label: 'الخطة',
        type: SukoonFieldType.chips,
        options: ['مجانية', 'احترافية', 'فرق'], step: 2),
    SukoonFormField(id: 'budget', label: 'الميزانية',
        type: SukoonFieldType.slider, min: 0, max: 500, step: 2),
  ],
);

SukoonSchemaForm(
  schema: schema,
  submitLabel: 'إنشاء الحساب',
  showIslandSuccess: true,
  successMessage: 'أهلًا بك في سكون',
  onSubmit: (values) { /* Map<String, Object?> */ },
)
```

- الأنواع: text, email, phone, password, otp, dropdown, chips, slider,
  toggle, date, rating.
- `step` يبدأ من 1؛ الحقول بلا خطوة (0) تنضم للخطوة الأولى.
  بدون أي خطوات تُقسَّم الحقول تلقائيًا (3 في كل خطوة).
- التحقق عربي: مطلوب، بريد صحيح، هاتف 9–15 رقمًا، كلمة مرور
  (`min` أو 8)، OTP (`max` أو 4–6). `validator` مخصص مدعوم.
- المخطط قابل للتحويل JSON: `SukoonFormSchema.fromJson/toJson` —
  ابنِ نماذج من الخادم دون تحديث التطبيق.
- القيم تُحفظ عند التنقل بين الخطوات، وشريط تقدم بذرة يوضح الموضع.
