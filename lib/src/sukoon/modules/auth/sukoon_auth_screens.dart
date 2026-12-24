// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
//
// Sukoon v7 auth: login / register / forgot-password flow screens with
// Arabic validation, password visibility toggles, social sign-in buttons,
// and a password-strength meter with a live rules checklist. The screens
// are presentational — the host performs the real authentication.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../input_border.dart';
import '../../../divider.dart';
import '../../../icon_button.dart';
import '../../../icons.dart';
import '../../../ink_well.dart';
import '../../../input_decorator.dart';
import '../../../material.dart';
import '../../../text_field.dart';
import '../../app/sukoon_app.dart';
import '../../sukoon_shapes.dart';
import '../../sukoon_tokens.dart';

// ---------------------------------------------------------------------------
// Validation (pure, testable)
// ---------------------------------------------------------------------------

/// مدقّقات عربية لحقول المصادقة — Arabic validators for auth fields.
///
/// Each returns `null` when valid, otherwise an Arabic error message.
abstract final class SukoonAuthValidators {
  static final RegExp _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');
  static final RegExp _phoneRe = RegExp(r'^\+?[0-9٠-٩\s-]{8,16}$');

  /// تدقيق البريد الإلكتروني — email validation.
  static String? email(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'أدخل البريد الإلكتروني';
    if (!_emailRe.hasMatch(v)) return 'بريد إلكتروني غير صحيح';
    return null;
  }

  /// تدقيق رقم الهاتف — phone validation (Arabic digits accepted).
  static String? phone(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'أدخل رقم الهاتف';
    if (!_phoneRe.hasMatch(v)) return 'رقم هاتف غير صحيح';
    return null;
  }

  /// تدقيق الاسم — name validation.
  static String? name(String? value) {
    final String v = (value ?? '').trim();
    if (v.isEmpty) return 'أدخل الاسم';
    if (v.length < 2) return 'الاسم قصير جدًا';
    return null;
  }

  /// تدقيق كلمة المرور عند تسجيل الدخول — login password (non-empty).
  static String? loginPassword(String? value) {
    if ((value ?? '').isEmpty) return 'أدخل كلمة المرور';
    return null;
  }

  /// تدقيق كلمة مرور جديدة — new password (strength rules enforced).
  static String? newPassword(String? value) {
    final String v = value ?? '';
    if (v.isEmpty) return 'أدخل كلمة المرور';
    if (v.length < 8) return 'كلمة المرور ٨ أحرف على الأقل';
    return null;
  }

  /// تدقيق تأكيد كلمة المرور — confirm-password match.
  static String? confirmPassword(String? value, String original) {
    if ((value ?? '').isEmpty) return 'أعد كتابة كلمة المرور';
    if (value != original) return 'كلمتا المرور غير متطابقتين';
    return null;
  }
}

// ---------------------------------------------------------------------------
// Password strength
// ---------------------------------------------------------------------------

/// مستوى قوة كلمة المرور — password strength level.
enum SukoonPasswordStrength {
  /// ضعيفة جدًا — very weak.
  veryWeak('ضعيفة جدًا', 0.15),

  /// ضعيفة — weak.
  weak('ضعيفة', 0.35),

  /// متوسطة — fair.
  fair('متوسطة', 0.55),

  /// قوية — strong.
  strong('قوية', 0.8),

  /// ممتازة — excellent.
  excellent('ممتازة', 1.0);

  const SukoonPasswordStrength(this.arabicLabel, this.fraction);

  /// الاسم بالعربية — Arabic label.
  final String arabicLabel;

  /// نسبة الامتلاء في المقياس — meter fill fraction.
  final double fraction;
}

/// قاعدة واحدة من قواعد كلمة المرور — one password rule + whether it passes.
class SukoonPasswordRule {
  const SukoonPasswordRule(this.arabicLabel, this.passed);

  /// وصف القاعدة — rule description.
  final String arabicLabel;

  /// هل تحققت — whether the password satisfies it.
  final bool passed;
}

/// نتيجة تقييم كلمة مرور — result of evaluating a password.
class SukoonPasswordEvaluation {
  const SukoonPasswordEvaluation({
    required this.strength,
    required this.score,
    required this.rules,
  });

  /// المستوى — strength level.
  final SukoonPasswordStrength strength;

  /// النقاط ٠–١٠٠ — numeric score 0–100.
  final int score;

  /// القواعد وحالتها — rules checklist state.
  final List<SukoonPasswordRule> rules;

  /// عدد القواعد المتحققة — how many rules pass.
  int get passedCount => rules.where((SukoonPasswordRule r) => r.passed).length;
}

/// مقيّم قوة كلمات المرور — pure password-strength evaluator.
abstract final class SukoonPasswordEvaluator {
  static const List<String> _common = <String>[
    'password',
    '123456',
    '12345678',
    'qwerty',
    '111111',
    'abc123',
    'كلمةالمرور',
    '123456789',
    'password1',
    'iloveyou',
  ];

  /// تقييم كلمة مرور — evaluate [password] into score + rules.
  static SukoonPasswordEvaluation evaluate(String password) {
    final bool length8 = password.length >= 8;
    final bool length12 = password.length >= 12;
    final bool lower = RegExp(r'[a-z]').hasMatch(password);
    final bool upper = RegExp(r'[A-Z]').hasMatch(password);
    final bool digit = RegExp(r'[0-9٠-٩]').hasMatch(password);
    final bool symbol =
        RegExp(r'[^A-Za-z0-9٠-٩\s]').hasMatch(password) ||
        RegExp(r'[؀-ۿ]').hasMatch(password) && password.length >= 10;
    final bool notCommon =
        !_common.contains(password.toLowerCase()) &&
        !RegExp(r'^(.)\1+$').hasMatch(password);

    final List<SukoonPasswordRule> rules = <SukoonPasswordRule>[
      SukoonPasswordRule('٨ أحرف على الأقل', length8),
      SukoonPasswordRule('١٢ حرفًا أو أكثر (أقوى)', length12),
      SukoonPasswordRule('حرف كبير وحرف صغير', lower && upper),
      SukoonPasswordRule('رقم واحد على الأقل', digit),
      SukoonPasswordRule('رمز خاص مثل ! أو #', symbol),
      SukoonPasswordRule('ليست كلمة شائعة', notCommon && password.isNotEmpty),
    ];

    int score = 0;
    if (password.isNotEmpty) {
      score += (password.length.clamp(0, 16) / 16 * 35).round();
      if (lower && upper) score += 15;
      if (digit) score += 15;
      if (symbol) score += 20;
      if (length12) score += 15;
      if (!notCommon) score = score.clamp(0, 20);
      score = score.clamp(0, 100);
    }

    final SukoonPasswordStrength strength = switch (score) {
      < 25 => SukoonPasswordStrength.veryWeak,
      < 45 => SukoonPasswordStrength.weak,
      < 65 => SukoonPasswordStrength.fair,
      < 85 => SukoonPasswordStrength.strong,
      _ => SukoonPasswordStrength.excellent,
    };
    return SukoonPasswordEvaluation(
      strength: strength,
      score: score,
      rules: rules,
    );
  }
}

/// مقياس قوة كلمة المرور مع قائمة القواعد.
///
/// Password-strength meter: animated petal bar, Arabic level label and an
/// optional live rules checklist. Re-evaluates on every [password] change.
class SukoonPasswordStrengthMeter extends StatelessWidget {
  const SukoonPasswordStrengthMeter({
    super.key,
    required this.password,
    this.showRules = true,
  });

  /// كلمة المرور الحالية — current password text.
  final String password;

  /// إظهار قائمة القواعد — show the rules checklist.
  final bool showRules;

  Color _color(BuildContext context, SukoonPasswordStrength s) {
    final colors = context.colors;
    return switch (s) {
      SukoonPasswordStrength.veryWeak => colors.error,
      SukoonPasswordStrength.weak => const Color(0xFFD97A2B),
      SukoonPasswordStrength.fair => SukoonColors.lightSeed,
      SukoonPasswordStrength.strong => colors.primary,
      SukoonPasswordStrength.excellent => colors.tertiary,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final SukoonPasswordEvaluation eval = SukoonPasswordEvaluator.evaluate(
      password,
    );
    final Color color = _color(context, eval.strength);
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      container: true,
      label: password.isEmpty
          ? 'قوة كلمة المرور: لم تُدخل بعد'
          : 'قوة كلمة المرور: ${eval.strength.arabicLabel}، '
                '${eval.passedCount} من ${eval.rules.length} قواعد',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              for (int i = 0; i < 5; i++) ...<Widget>[
                if (i > 0) const SizedBox(width: SukoonSpacing.xxs),
                Expanded(
                  child: AnimatedContainer(
                    duration: reduce ? Duration.zero : SukoonMotion.bloom,
                    curve: SukoonMotion.bloomCurve,
                    height: 8,
                    decoration: BoxDecoration(
                      color: password.isNotEmpty && i <= eval.strength.index
                          ? color
                          : colors.surfaceContainerHighest,
                      borderRadius: BorderRadiusDirectional.only(
                        topStart: const Radius.circular(4),
                        topEnd: const Radius.circular(4),
                        bottomEnd: const Radius.circular(4),
                        bottomStart: Radius.circular(i == 0 ? 4 : 1),
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(width: SukoonSpacing.sm),
              Text(
                password.isEmpty ? '—' : eval.strength.arabicLabel,
                style: context.textTheme.labelLarge?.copyWith(color: color),
              ),
            ],
          ),
          if (showRules) ...<Widget>[
            const SizedBox(height: SukoonSpacing.sm),
            for (final SukoonPasswordRule rule in eval.rules)
              Padding(
                padding: const EdgeInsets.only(bottom: SukoonSpacing.xxs),
                child: Row(
                  children: <Widget>[
                    Icon(
                      rule.passed
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      size: 16,
                      color: rule.passed
                          ? colors.primary
                          : colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: SukoonSpacing.xs),
                    Text(
                      rule.arabicLabel,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: rule.passed
                            ? colors.onSurface
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared auth building blocks
// ---------------------------------------------------------------------------

/// مزوّد تسجيل اجتماعي — social sign-in provider.
enum SukoonSocialProvider {
  /// جوجل — Google.
  google('جوجل', 'G'),

  /// آبل — Apple.
  apple('آبل', ''),

  /// فيسبوك — Facebook.
  facebook('فيسبوك', 'f'),

  /// إكس — X.
  x('إكس', '𝕏');

  const SukoonSocialProvider(this.arabicLabel, this.glyph);

  /// الاسم بالعربية — Arabic name.
  final String arabicLabel;

  /// رمز مرسوم نصيًا — text glyph (no brand assets bundled).
  final String glyph;
}

/// زر تسجيل دخول اجتماعي — social sign-in button (glyph, no brand assets).
class SukoonSocialAuthButton extends StatelessWidget {
  const SukoonSocialAuthButton({
    super.key,
    required this.provider,
    required this.onTap,
    this.compact = false,
  });

  /// المزوّد — provider.
  final SukoonSocialProvider provider;

  /// عند النقر — tapped.
  final VoidCallback onTap;

  /// أيقونة فقط — icon-only circle.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final Widget glyph = provider == SukoonSocialProvider.apple
        ? Icon(Icons.apple, size: 22, color: colors.onSurface)
        : Text(
            provider.glyph,
            style: context.textTheme.titleMedium?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w800,
            ),
          );
    return Semantics(
      button: true,
      label: 'المتابعة عبر ${provider.arabicLabel}',
      child: Material(
        color: colors.surfaceContainerLow,
        shape: compact
            ? CircleBorder(side: BorderSide(color: colors.outlineVariant))
            : SukoonPetalBorder(
                radius: SukoonRadius.md,
                side: BorderSide(color: colors.outlineVariant),
              ),
        child: InkWell(
          customBorder: compact
              ? const CircleBorder()
              : const SukoonPetalBorder(radius: SukoonRadius.md),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: SizedBox(
            width: compact ? 56 : null,
            height: 56,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 0 : SukoonSpacing.md,
              ),
              child: Row(
                mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  glyph,
                  if (!compact) ...<Widget>[
                    const SizedBox(width: SukoonSpacing.sm),
                    Text(
                      'المتابعة عبر ${provider.arabicLabel}',
                      style: context.textTheme.labelLarge,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// فاصل «أو» — "or" divider between form and social buttons.
class SukoonAuthDivider extends StatelessWidget {
  const SukoonAuthDivider({super.key, this.label = 'أو تابع عبر'});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: <Widget>[
        Expanded(child: Divider(color: colors.outlineVariant)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: SukoonSpacing.sm),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const SukoonSeedDot(size: 7),
              const SizedBox(width: SukoonSpacing.xs),
              Text(
                label,
                style: context.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(width: SukoonSpacing.xs),
              const SukoonSeedDot(size: 7),
            ],
          ),
        ),
        Expanded(child: Divider(color: colors.outlineVariant)),
      ],
    );
  }
}

/// حقل مصادقة بملصق وخطأ عربي — labelled auth text field with error line.
class SukoonAuthField extends StatelessWidget {
  const SukoonAuthField({
    super.key,
    required this.controller,
    required this.label,
    this.hint,
    this.icon,
    this.errorText,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.suffix,
    this.autofillHints,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final IconData? icon;
  final String? errorText;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffix;
  final List<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(label, style: context.textTheme.labelLarge),
        const SizedBox(height: SukoonSpacing.xs),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          autofillHints: autofillHints,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: icon == null ? null : Icon(icon),
            suffixIcon: suffix,
            errorText: errorText,
            filled: true,
            fillColor: colors.surfaceContainerLow,
            border: OutlineInputBorder(
              borderRadius: SukoonRadius.petalFixed,
              borderSide: BorderSide(color: colors.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: SukoonRadius.petalFixed,
              borderSide: BorderSide(color: colors.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: SukoonRadius.petalFixed,
              borderSide: BorderSide(color: colors.primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: SukoonRadius.petalFixed,
              borderSide: BorderSide(color: colors.error),
            ),
          ),
        ),
      ],
    );
  }
}

/// زر كلمة مرور بإظهار/إخفاء — password field with visibility toggle.
class SukoonPasswordField extends StatefulWidget {
  const SukoonPasswordField({
    super.key,
    required this.controller,
    this.label = 'كلمة المرور',
    this.hint = '••••••••',
    this.errorText,
    this.onChanged,
    this.onSubmitted,
    this.textInputAction = TextInputAction.done,
  });

  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputAction? textInputAction;

  @override
  State<SukoonPasswordField> createState() => _SukoonPasswordFieldState();
}

class _SukoonPasswordFieldState extends State<SukoonPasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    return SukoonAuthField(
      controller: widget.controller,
      label: widget.label,
      hint: widget.hint,
      icon: Icons.lock_outline,
      errorText: widget.errorText,
      obscure: !_visible,
      textInputAction: widget.textInputAction,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      autofillHints: const <String>[AutofillHints.password],
      suffix: Semantics(
        button: true,
        label: _visible ? 'إخفاء كلمة المرور' : 'إظهار كلمة المرور',
        child: IconButton(
          icon: Icon(
            _visible
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
          ),
          onPressed: () => setState(() => _visible = !_visible),
        ),
      ),
    );
  }
}

/// زر الإجراء الرئيسي في شاشات المصادقة — primary auth CTA with loading.
class SukoonAuthPrimaryButton extends StatelessWidget {
  const SukoonAuthPrimaryButton({
    super.key,
    required this.label,
    required this.onTap,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bool enabled = onTap != null && !loading;
    return Semantics(
      button: true,
      enabled: enabled,
      label: loading ? 'جارٍ التنفيذ' : label,
      child: Material(
        color: enabled ? colors.primary : colors.surfaceContainerHighest,
        shape: const SukoonPetalBorder(radius: SukoonRadius.md),
        child: InkWell(
          customBorder: const SukoonPetalBorder(radius: SukoonRadius.md),
          onTap: enabled
              ? () {
                  HapticFeedback.mediumImpact();
                  onTap!();
                }
              : null,
          child: SizedBox(
            height: 56,
            child: Center(
              child: loading
                  ? const SukoonSeedLoader(size: 28)
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          label,
                          style: context.textTheme.titleMedium?.copyWith(
                            color: enabled
                                ? colors.onPrimary
                                : colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: SukoonSpacing.xs),
                        const SukoonSeedDot(size: 8),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _authHeader(
  BuildContext context, {
  required String title,
  required String subtitle,
  IconData icon = Icons.spa_outlined,
}) {
  final colors = context.colors;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Container(
        width: 64,
        height: 64,
        decoration: ShapeDecoration(
          color: colors.primaryContainer,
          shape: const SukoonPetalBorder(radius: SukoonRadius.lg),
        ),
        child: Icon(icon, size: 32, color: colors.onPrimaryContainer),
      ),
      const SizedBox(height: SukoonSpacing.lg),
      Text(title, style: context.textTheme.headlineMedium),
      const SizedBox(height: SukoonSpacing.xs),
      Text(
        subtitle,
        style: context.textTheme.bodyMedium?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
    ],
  );
}

Widget _socialRow(
  BuildContext context,
  void Function(SukoonSocialProvider)? onSocial,
) {
  if (onSocial == null) return const SizedBox.shrink();
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      const SizedBox(height: SukoonSpacing.xl),
      const SukoonAuthDivider(),
      const SizedBox(height: SukoonSpacing.md),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          for (final SukoonSocialProvider p
              in SukoonSocialProvider.values) ...<Widget>[
            if (p != SukoonSocialProvider.values.first)
              const SizedBox(width: SukoonSpacing.sm),
            SukoonSocialAuthButton(
              provider: p,
              compact: true,
              onTap: () => onSocial(p),
            ),
          ],
        ],
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Login screen
// ---------------------------------------------------------------------------

/// شاشة تسجيل الدخول — login flow screen.
///
/// Arabic validation on submit (and live after the first attempt),
/// password visibility, remember-me toggle, forgot-password link and
/// social buttons. [onSubmit] receives the validated credentials.
class SukoonLoginScreen extends StatefulWidget {
  const SukoonLoginScreen({
    super.key,
    this.title = 'أهلًا بعودتك',
    this.subtitle = 'سجّل دخولك لمتابعة يومك بهدوء',
    this.loading = false,
    this.onSubmit,
    this.onForgotPassword,
    this.onCreateAccount,
    this.onSocial,
  });

  final String title;
  final String subtitle;
  final bool loading;

  /// بيانات صحيحة جاهزة للإرسال — validated (email, password, rememberMe).
  final void Function(String email, String password, bool rememberMe)? onSubmit;

  /// نسيت كلمة المرور — forgot-password tapped.
  final VoidCallback? onForgotPassword;

  /// إنشاء حساب — create-account tapped.
  final VoidCallback? onCreateAccount;

  /// تسجيل اجتماعي — social provider tapped.
  final void Function(SukoonSocialProvider)? onSocial;

  @override
  State<SukoonLoginScreen> createState() => _SukoonLoginScreenState();
}

class _SukoonLoginScreenState extends State<SukoonLoginScreen> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _remember = true;
  bool _attempted = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? get _emailError =>
      _attempted ? SukoonAuthValidators.email(_email.text) : null;
  String? get _passwordError =>
      _attempted ? SukoonAuthValidators.loginPassword(_password.text) : null;

  void _submit() {
    setState(() => _attempted = true);
    if (_emailError != null || _passwordError != null) {
      HapticFeedback.heavyImpact();
      return;
    }
    widget.onSubmit?.call(_email.text.trim(), _password.text, _remember);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _authHeader(context, title: widget.title, subtitle: widget.subtitle),
          const SizedBox(height: SukoonSpacing.xl),
          SukoonAuthField(
            controller: _email,
            label: 'البريد الإلكتروني',
            hint: 'name@example.com',
            icon: Icons.mail_outline,
            errorText: _emailError,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.email],
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: SukoonSpacing.md),
          SukoonPasswordField(
            controller: _password,
            errorText: _passwordError,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          Row(
            children: <Widget>[
              Semantics(
                toggled: _remember,
                label: 'تذكّرني',
                child: GestureDetector(
                  onTap: () => setState(() => _remember = !_remember),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        _remember
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        size: 22,
                        color: _remember
                            ? colors.primary
                            : colors.onSurfaceVariant,
                      ),
                      const SizedBox(width: SukoonSpacing.xs),
                      Text('تذكّرني', style: context.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              if (widget.onForgotPassword != null)
                GestureDetector(
                  onTap: widget.onForgotPassword,
                  child: Text(
                    'نسيت كلمة المرور؟',
                    style: context.textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.lg),
          SukoonAuthPrimaryButton(
            label: 'تسجيل الدخول',
            loading: widget.loading,
            onTap: _submit,
          ),
          _socialRow(context, widget.onSocial),
          if (widget.onCreateAccount != null) ...<Widget>[
            const SizedBox(height: SukoonSpacing.xl),
            Center(
              child: GestureDetector(
                onTap: widget.onCreateAccount,
                child: Text.rich(
                  TextSpan(
                    text: 'ليس لديك حساب؟ ',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    children: <InlineSpan>[
                      TextSpan(
                        text: 'إنشاء حساب',
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Register screen
// ---------------------------------------------------------------------------

/// شاشة إنشاء حساب — register flow screen with strength meter + terms.
class SukoonRegisterScreen extends StatefulWidget {
  const SukoonRegisterScreen({
    super.key,
    this.title = 'حساب جديد',
    this.subtitle = 'ابدأ رحلتك مع سكون في دقيقة',
    this.loading = false,
    this.onSubmit,
    this.onSignIn,
    this.onSocial,
    this.onTerms,
  });

  final String title;
  final String subtitle;
  final bool loading;

  /// بيانات صحيحة — validated (name, email, password).
  final void Function(String name, String email, String password)? onSubmit;

  /// لدي حساب — sign-in tapped.
  final VoidCallback? onSignIn;

  /// تسجيل اجتماعي — social provider tapped.
  final void Function(SukoonSocialProvider)? onSocial;

  /// الشروط والأحكام — terms tapped.
  final VoidCallback? onTerms;

  @override
  State<SukoonRegisterScreen> createState() => _SukoonRegisterScreenState();
}

class _SukoonRegisterScreenState extends State<SukoonRegisterScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirm = TextEditingController();
  bool _terms = false;
  bool _attempted = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _attempted = true);
    final bool ok =
        SukoonAuthValidators.name(_name.text) == null &&
        SukoonAuthValidators.email(_email.text) == null &&
        SukoonAuthValidators.newPassword(_password.text) == null &&
        SukoonAuthValidators.confirmPassword(_confirm.text, _password.text) ==
            null &&
        _terms;
    if (!ok) {
      HapticFeedback.heavyImpact();
      return;
    }
    widget.onSubmit?.call(
      _name.text.trim(),
      _email.text.trim(),
      _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _authHeader(
            context,
            title: widget.title,
            subtitle: widget.subtitle,
            icon: Icons.person_add_outlined,
          ),
          const SizedBox(height: SukoonSpacing.xl),
          SukoonAuthField(
            controller: _name,
            label: 'الاسم الكامل',
            hint: 'مثال: سارة حسين',
            icon: Icons.person_outline,
            errorText: _attempted
                ? SukoonAuthValidators.name(_name.text)
                : null,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.name],
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: SukoonSpacing.md),
          SukoonAuthField(
            controller: _email,
            label: 'البريد الإلكتروني',
            hint: 'name@example.com',
            icon: Icons.mail_outline,
            errorText: _attempted
                ? SukoonAuthValidators.email(_email.text)
                : null,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.email],
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: SukoonSpacing.md),
          SukoonPasswordField(
            controller: _password,
            label: 'كلمة مرور جديدة',
            errorText: _attempted
                ? SukoonAuthValidators.newPassword(_password.text)
                : null,
            textInputAction: TextInputAction.next,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: SukoonSpacing.sm),
          SukoonPasswordStrengthMeter(password: _password.text),
          const SizedBox(height: SukoonSpacing.md),
          SukoonPasswordField(
            controller: _confirm,
            label: 'تأكيد كلمة المرور',
            errorText: _attempted
                ? SukoonAuthValidators.confirmPassword(
                    _confirm.text,
                    _password.text,
                  )
                : null,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: SukoonSpacing.md),
          Semantics(
            toggled: _terms,
            label: 'أوافق على الشروط والأحكام',
            child: GestureDetector(
              onTap: () => setState(() => _terms = !_terms),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    _terms ? Icons.check_box : Icons.check_box_outline_blank,
                    size: 22,
                    color: _attempted && !_terms
                        ? colors.error
                        : _terms
                        ? colors.primary
                        : colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: SukoonSpacing.xs),
                  Expanded(
                    child: Text(
                      'أوافق على الشروط والأحكام وسياسة الخصوصية',
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: _attempted && !_terms
                            ? colors.error
                            : colors.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_attempted && !_terms)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: SukoonSpacing.xl,
                top: SukoonSpacing.xxs,
              ),
              child: Text(
                'يجب الموافقة على الشروط للمتابعة',
                style: context.textTheme.bodySmall?.copyWith(
                  color: colors.error,
                ),
              ),
            ),
          const SizedBox(height: SukoonSpacing.lg),
          SukoonAuthPrimaryButton(
            label: 'إنشاء الحساب',
            loading: widget.loading,
            onTap: _submit,
          ),
          _socialRow(context, widget.onSocial),
          if (widget.onSignIn != null) ...<Widget>[
            const SizedBox(height: SukoonSpacing.xl),
            Center(
              child: GestureDetector(
                onTap: widget.onSignIn,
                child: Text.rich(
                  TextSpan(
                    text: 'لديك حساب بالفعل؟ ',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                    children: <InlineSpan>[
                      TextSpan(
                        text: 'تسجيل الدخول',
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Forgot password screen
// ---------------------------------------------------------------------------

/// شاشة استعادة كلمة المرور — forgot-password screen with sent state.
class SukoonForgotPasswordScreen extends StatefulWidget {
  const SukoonForgotPasswordScreen({
    super.key,
    this.loading = false,
    this.sent = false,
    this.onSubmit,
    this.onBackToLogin,
    this.onResend,
  });

  final bool loading;

  /// أُرسل الرابط — show the "check your inbox" state.
  final bool sent;

  /// بريد صحيح للإرسال — validated email to send the reset link to.
  final ValueChanged<String>? onSubmit;

  /// عودة لتسجيل الدخول — back to login tapped.
  final VoidCallback? onBackToLogin;

  /// إعادة إرسال — resend tapped (sent state).
  final VoidCallback? onResend;

  @override
  State<SukoonForgotPasswordScreen> createState() =>
      _SukoonForgotPasswordScreenState();
}

class _SukoonForgotPasswordScreenState
    extends State<SukoonForgotPasswordScreen> {
  final TextEditingController _email = TextEditingController();
  bool _attempted = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _attempted = true);
    if (SukoonAuthValidators.email(_email.text) != null) {
      HapticFeedback.heavyImpact();
      return;
    }
    widget.onSubmit?.call(_email.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (widget.sent) {
      return Padding(
        padding: const EdgeInsets.all(SukoonSpacing.page),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _authHeader(
              context,
              title: 'تحقق من بريدك',
              subtitle:
                  'أرسلنا رابط استعادة كلمة المرور إلى بريدك. '
                  'الرابط صالح لمدة ساعة واحدة.',
              icon: Icons.mark_email_read_outlined,
            ),
            const SizedBox(height: SukoonSpacing.xl),
            SukoonAuthPrimaryButton(
              label: 'عودة لتسجيل الدخول',
              onTap: widget.onBackToLogin,
            ),
            if (widget.onResend != null) ...<Widget>[
              const SizedBox(height: SukoonSpacing.md),
              Center(
                child: GestureDetector(
                  onTap: widget.onResend,
                  child: Text(
                    'لم يصلك الرابط؟ إعادة الإرسال',
                    style: context.textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(SukoonSpacing.page),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _authHeader(
            context,
            title: 'نسيت كلمة المرور؟',
            subtitle: 'أدخل بريدك وسنرسل لك رابطًا لتعيين كلمة مرور جديدة',
            icon: Icons.lock_reset_outlined,
          ),
          const SizedBox(height: SukoonSpacing.xl),
          SukoonAuthField(
            controller: _email,
            label: 'البريد الإلكتروني',
            hint: 'name@example.com',
            icon: Icons.mail_outline,
            errorText: _attempted
                ? SukoonAuthValidators.email(_email.text)
                : null,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const <String>[AutofillHints.email],
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: SukoonSpacing.lg),
          SukoonAuthPrimaryButton(
            label: 'إرسال رابط الاستعادة',
            loading: widget.loading,
            onTap: _submit,
          ),
          if (widget.onBackToLogin != null) ...<Widget>[
            const SizedBox(height: SukoonSpacing.md),
            Center(
              child: GestureDetector(
                onTap: widget.onBackToLogin,
                child: Text(
                  'عودة لتسجيل الدخول',
                  style: context.textTheme.labelLarge?.copyWith(
                    color: colors.primary,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// تدفق مصادقة متعدد الخطوات — auth flow shell switching login/register/
/// forgot with a petal progress header. Host keeps real auth logic.
class SukoonAuthFlow extends StatefulWidget {
  const SukoonAuthFlow({
    super.key,
    this.onLogin,
    this.onRegister,
    this.onForgot,
    this.onSocial,
    this.loading = false,
    this.forgotSent = false,
  });

  final void Function(String, String, bool)? onLogin;
  final void Function(String, String, String)? onRegister;
  final ValueChanged<String>? onForgot;
  final void Function(SukoonSocialProvider)? onSocial;
  final bool loading;
  final bool forgotSent;

  @override
  State<SukoonAuthFlow> createState() => _SukoonAuthFlowState();
}

enum _AuthStep { login, register, forgot }

class _SukoonAuthFlowState extends State<SukoonAuthFlow> {
  _AuthStep _step = _AuthStep.login;

  @override
  Widget build(BuildContext context) {
    final bool reduce = MediaQuery.disableAnimationsOf(context);
    final Widget body = switch (_step) {
      _AuthStep.login => SukoonLoginScreen(
        key: const ValueKey<String>('login'),
        loading: widget.loading,
        onSubmit: widget.onLogin,
        onForgotPassword: () => setState(() => _step = _AuthStep.forgot),
        onCreateAccount: () => setState(() => _step = _AuthStep.register),
        onSocial: widget.onSocial,
      ),
      _AuthStep.register => SukoonRegisterScreen(
        key: const ValueKey<String>('register'),
        loading: widget.loading,
        onSubmit: widget.onRegister,
        onSignIn: () => setState(() => _step = _AuthStep.login),
        onSocial: widget.onSocial,
      ),
      _AuthStep.forgot => SukoonForgotPasswordScreen(
        key: const ValueKey<String>('forgot'),
        loading: widget.loading,
        sent: widget.forgotSent,
        onSubmit: widget.onForgot,
        onBackToLogin: () => setState(() => _step = _AuthStep.login),
      ),
    };
    return AnimatedSwitcher(
      duration: reduce ? Duration.zero : SukoonMotion.travel,
      switchInCurve: SukoonMotion.travelCurve,
      switchOutCurve: SukoonMotion.travelCurve,
      transitionBuilder: (Widget child, Animation<double> animation) {
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.04, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: body,
    );
  }
}
