// Copyright 2026 The Sukoon UI Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../bottom_sheet.dart';
import '../../choice_chip.dart';
import '../../color_scheme.dart';
import '../../colors.dart';
import '../../date_picker.dart';
import '../../filled_button.dart';
import '../../icons.dart';
import '../../input_border.dart';
import '../../ink_well.dart';
import '../../input_decorator.dart';
import '../../list_tile.dart';
import '../../material.dart';
import '../../outlined_button.dart';
import '../../slider.dart';
import '../../switch.dart';
import '../../text_field.dart';
import '../app/sukoon_app.dart';
import '../island/sukoon_island.dart';
import '../sukoon_shapes.dart';
import '../sukoon_tokens.dart';

/// Sukoon Schema Forms — describe a form as data, get a calm,
/// multi-step, Arabic-first form with validation.
///
/// ```dart
/// final schema = SukoonFormSchema.fromJson({
///   'title': 'إنشاء حساب',
///   'fields': [
///     {'id': 'name', 'label': 'الاسم', 'type': 'text', 'required': true},
///     {'id': 'email', 'label': 'البريد الإلكتروني', 'type': 'email',
///      'required': true, 'step': 1},
///     {'id': 'plan', 'label': 'الباقة', 'type': 'chips', 'step': 2,
///      'options': ['الأساسية', 'الاحترافية']},
///   ],
/// });
/// SukoonSchemaForm(
///   schema: schema,
///   showIslandSuccess: true,
///   onSubmit: (values) => save(values),
/// )
/// ```
///
/// Fields group into steps by their `step` number when any field sets
/// one; otherwise they chunk by [SukoonSchemaForm.fieldsPerStep].
/// Values survive step navigation, validation messages are Arabic,
/// and a golden-seed progress bar tracks the journey. Because the
/// schema is plain JSON, forms can be served from a backend and
/// rendered natively with zero app updates.

/// Kind of input a [SukoonFormField] renders.
enum SukoonFieldType {
  /// Free text.
  text,

  /// Email address (validated, email keyboard).
  email,

  /// Phone number (validated, phone keyboard).
  phone,

  /// Password (obscured, minimum length validated).
  password,

  /// One-time code (numeric, length validated).
  otp,

  /// Single choice from [SukoonFormField.options], petal bottom sheet.
  dropdown,

  /// Single choice from options, rendered as chips.
  chips,

  /// Numeric slider between min and max.
  slider,

  /// Boolean switch.
  toggle,

  /// Date picker; value is a [DateTime].
  date,

  /// 1–5 star rating; value is an int.
  rating;

  /// Parses a JSON type name, defaulting to [text] for unknown values
  /// so a newer backend schema never crashes an older app.
  static SukoonFieldType fromName(String? name) {
    for (final SukoonFieldType type in values) {
      if (type.name == name) return type;
    }
    return SukoonFieldType.text;
  }
}

/// One field in a [SukoonFormSchema] — pure data, JSON-round-trippable.
@immutable
class SukoonFormField {
  const SukoonFormField({
    required this.id,
    required this.label,
    this.type = SukoonFieldType.text,
    this.required = false,
    this.hint,
    this.options = const <String>[],
    this.min,
    this.max,
    this.step = 0,
    this.initialValue,
    this.validator,
  });

  /// Builds a field from its JSON map (see [toJson] for the shape).
  factory SukoonFormField.fromJson(Map<String, dynamic> json) {
    return SukoonFormField(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      type: SukoonFieldType.fromName(json['type'] as String?),
      required: json['required'] as bool? ?? false,
      hint: json['hint'] as String?,
      options: <String>[
        for (final Object? option in json['options'] as List? ?? const [])
          option.toString(),
      ],
      min: (json['min'] as num?)?.toDouble(),
      max: (json['max'] as num?)?.toDouble(),
      step: (json['step'] as num?)?.toInt() ?? 0,
      initialValue: json['initialValue'],
    );
  }

  /// Stable key in the submitted values map.
  final String id;

  /// Arabic-first display label.
  final String label;

  /// Input kind.
  final SukoonFieldType type;

  /// Whether an empty value blocks progression.
  final bool required;

  /// Optional placeholder / helper text.
  final String? hint;

  /// Choices for [SukoonFieldType.dropdown] and [SukoonFieldType.chips].
  final List<String> options;

  /// Lower bound: slider minimum, or password minimum length when set.
  final double? min;

  /// Upper bound: slider maximum, or expected OTP length when set.
  final double? max;

  /// Step group (1-based). Zero means "unassigned" — see
  /// [SukoonFormSchema.steps].
  final int step;

  /// Starting value (String / num / bool depending on [type]).
  final Object? initialValue;

  /// Custom validator override: return an Arabic error message or
  /// null. Runs after the built-in checks pass. Not serialized.
  final String? Function(Object? value)? validator;

  /// Whether this field edits through a text controller.
  bool get isTextLike => switch (type) {
    SukoonFieldType.text ||
    SukoonFieldType.email ||
    SukoonFieldType.phone ||
    SukoonFieldType.password ||
    SukoonFieldType.otp => true,
    _ => false,
  };

  /// JSON form of this field (validator excluded — it is code).
  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'label': label,
    'type': type.name,
    if (required) 'required': true,
    if (hint != null) 'hint': hint,
    if (options.isNotEmpty) 'options': options,
    if (min != null) 'min': min,
    if (max != null) 'max': max,
    if (step != 0) 'step': step,
    if (initialValue != null) 'initialValue': initialValue,
  };

  @override
  bool operator ==(Object other) =>
      other is SukoonFormField &&
      other.id == id &&
      other.label == label &&
      other.type == type &&
      other.required == required &&
      other.hint == hint &&
      other.min == min &&
      other.max == max &&
      other.step == step;

  @override
  int get hashCode =>
      Object.hash(id, label, type, required, hint, min, max, step);
}

/// A whole form as data: ordered [fields] plus optional [title].
@immutable
class SukoonFormSchema {
  const SukoonFormSchema({required this.fields, this.title, this.id});

  /// Builds a schema from JSON: `{'title': …, 'fields': [ … ]}`.
  factory SukoonFormSchema.fromJson(Map<String, dynamic> json) {
    return SukoonFormSchema(
      id: json['id'] as String?,
      title: json['title'] as String?,
      fields: <SukoonFormField>[
        for (final Object? field in json['fields'] as List? ?? const [])
          if (field is Map)
            SukoonFormField.fromJson(field.cast<String, dynamic>()),
      ],
    );
  }

  /// Optional schema identifier (analytics, backend versioning).
  final String? id;

  /// Optional Arabic form title shown above the progress bar.
  final String? title;

  /// Fields in display order.
  final List<SukoonFormField> fields;

  /// Fields grouped into steps. When any field declares a positive
  /// [SukoonFormField.step], fields group by it (unassigned fields
  /// join the first step, groups sort by step number); otherwise
  /// fields chunk into groups of [fieldsPerStep].
  List<List<SukoonFormField>> steps({int fieldsPerStep = 3}) {
    if (fields.isEmpty) return const <List<SukoonFormField>>[];
    final bool grouped = fields.any((SukoonFormField f) => f.step > 0);
    if (!grouped) {
      final int size = fieldsPerStep < 1 ? 1 : fieldsPerStep;
      return <List<SukoonFormField>>[
        for (int i = 0; i < fields.length; i += size)
          fields.sublist(
            i,
            i + size > fields.length ? fields.length : i + size,
          ),
      ];
    }
    final Map<int, List<SukoonFormField>> byStep =
        <int, List<SukoonFormField>>{};
    for (final SukoonFormField field in fields) {
      byStep.putIfAbsent(field.step, () => <SukoonFormField>[]).add(field);
    }
    final List<int> keys = byStep.keys.toList()..sort();
    final List<List<SukoonFormField>> result = <List<SukoonFormField>>[];
    for (final int key in keys) {
      if (key == 0) continue; // unassigned merge into the first step
      result.add(byStep[key]!);
    }
    if (byStep.containsKey(0)) {
      if (result.isEmpty) {
        result.add(byStep[0]!);
      } else {
        result.first.insertAll(0, byStep[0]!);
      }
    }
    return result;
  }

  /// JSON form of this schema.
  Map<String, dynamic> toJson() => <String, dynamic>{
    if (id != null) 'id': id,
    if (title != null) 'title': title,
    'fields': <Map<String, dynamic>>[
      for (final SukoonFormField field in fields) field.toJson(),
    ],
  };
}

/// Built-in Arabic validation. Pure and unit-testable; the form
/// widget is a thin shell over [validate].
abstract final class SukoonFormValidators {
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');
  static final RegExp _digitsPattern = RegExp(r'\D');

  /// Whether [value] counts as empty for required checks.
  static bool isEmpty(Object? value) =>
      value == null || (value is String && value.trim().isEmpty);

  /// Validates [value] against [field]; returns an Arabic error
  /// message, or null when valid. Empty optional fields always pass;
  /// a field's custom [SukoonFormField.validator] runs last.
  static String? validate(SukoonFormField field, Object? value) {
    if (isEmpty(value)) {
      return field.required ? 'هذا الحقل مطلوب' : null;
    }
    final String text = value.toString().trim();
    switch (field.type) {
      case SukoonFieldType.email:
        if (!_emailPattern.hasMatch(text)) {
          return 'أدخل بريدًا إلكترونيًا صحيحًا';
        }
      case SukoonFieldType.phone:
        final String digits = text.replaceAll(_digitsPattern, '');
        if (digits.length < 9 || digits.length > 15) {
          return 'أدخل رقم هاتف صحيحًا';
        }
      case SukoonFieldType.password:
        final int minLength = field.min?.toInt() ?? 8;
        if (text.length < minLength) {
          return 'كلمة المرور قصيرة — $minLength أحرف على الأقل';
        }
      case SukoonFieldType.otp:
        final String digits = text.replaceAll(_digitsPattern, '');
        final int? expected = field.max?.toInt();
        final bool ok = expected != null
            ? digits.length == expected
            : digits.length >= 4 && digits.length <= 6;
        if (!ok) return 'أدخل رمز التحقق كاملًا';
      case SukoonFieldType.slider:
        final double number = (value as num).toDouble();
        if ((field.min != null && number < field.min!) ||
            (field.max != null && number > field.max!)) {
          return 'القيمة خارج النطاق المسموح';
        }
      case SukoonFieldType.rating:
        if ((value as num) < 1) return 'اختر تقييمًا';
      case SukoonFieldType.text:
      case SukoonFieldType.dropdown:
      case SukoonFieldType.chips:
      case SukoonFieldType.toggle:
      case SukoonFieldType.date:
        break;
    }
    return field.validator?.call(value);
  }
}

/// Renders a [SukoonFormSchema] as a multi-step, petal-styled form.
///
/// Navigation validates the current step in Arabic before advancing;
/// values are preserved across steps; the final step submits through
/// [onSubmit] with a `Map<String, Object?>` keyed by field id
/// (text-like → String, slider → double, toggle → bool, date →
/// [DateTime], rating → int, dropdown/chips → String).
///
/// On success, [onSuccess] fires (analytics, navigation…) and, when
/// [showIslandSuccess] is true, a Sukoon Island success pill appears
/// — that path needs a `SukoonIslandHost` ancestor, as usual.
class SukoonSchemaForm extends StatefulWidget {
  const SukoonSchemaForm({
    super.key,
    required this.schema,
    required this.onSubmit,
    this.onSuccess,
    this.showIslandSuccess = false,
    this.successMessage = 'تم الإرسال بنجاح',
    this.fieldsPerStep = 3,
    this.initialValues = const <String, Object?>{},
    this.submitLabel = 'إرسال',
    this.nextLabel = 'التالي',
    this.backLabel = 'السابق',
  });

  /// The form definition.
  final SukoonFormSchema schema;

  /// Called with all values when the final step validates.
  final ValueChanged<Map<String, Object?>> onSubmit;

  /// Optional hook fired right after [onSubmit] (same values).
  final ValueChanged<Map<String, Object?>>? onSuccess;

  /// Show a Sukoon Island success pill after submission.
  final bool showIslandSuccess;

  /// Island success text when [showIslandSuccess] is on.
  final String successMessage;

  /// Chunk size when fields carry no explicit step numbers.
  final int fieldsPerStep;

  /// Prefilled values by field id (win over field initial values).
  final Map<String, Object?> initialValues;

  /// Final-step button label.
  final String submitLabel;

  /// Advance button label.
  final String nextLabel;

  /// Back button label.
  final String backLabel;

  @override
  State<SukoonSchemaForm> createState() => _SukoonSchemaFormState();
}

class _SukoonSchemaFormState extends State<SukoonSchemaForm> {
  late final List<List<SukoonFormField>> _steps = widget.schema.steps(
    fieldsPerStep: widget.fieldsPerStep,
  );
  final Map<String, Object?> _values = <String, Object?>{};
  final Map<String, String?> _errors = <String, String?>{};
  final Map<String, TextEditingController> _controllers =
      <String, TextEditingController>{};
  int _stepIndex = 0;

  @override
  void initState() {
    super.initState();
    for (final SukoonFormField field in widget.schema.fields) {
      final Object? initial =
          widget.initialValues[field.id] ?? field.initialValue;
      _values[field.id] = initial ?? _defaultFor(field);
      if (field.isTextLike) {
        _controllers[field.id] = TextEditingController(
          text: initial?.toString() ?? '',
        );
      }
    }
  }

  Object? _defaultFor(SukoonFormField field) => switch (field.type) {
    SukoonFieldType.slider => field.min ?? 0.0,
    SukoonFieldType.toggle => false,
    SukoonFieldType.rating => 0,
    _ => null,
  };

  @override
  void dispose() {
    for (final TextEditingController controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  bool get _isLastStep => _stepIndex >= _steps.length - 1;

  void _setValue(SukoonFormField field, Object? value) {
    setState(() {
      _values[field.id] = value;
      if (_errors[field.id] != null) _errors[field.id] = null;
    });
  }

  bool _validateStep() {
    bool valid = true;
    setState(() {
      for (final SukoonFormField field in _steps[_stepIndex]) {
        final String? error = SukoonFormValidators.validate(
          field,
          _values[field.id],
        );
        _errors[field.id] = error;
        if (error != null) valid = false;
      }
    });
    return valid;
  }

  void _next() {
    if (!_validateStep()) return;
    if (_isLastStep) {
      final Map<String, Object?> values = Map<String, Object?>.of(_values);
      widget.onSubmit(values);
      widget.onSuccess?.call(values);
      if (widget.showIslandSuccess && mounted) {
        SukoonIsland.success(context, widget.successMessage);
      }
    } else {
      setState(() => _stepIndex++);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_steps.isEmpty) return const SizedBox.shrink();
    final ColorScheme scheme = context.colors;
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Material(
      color: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (widget.schema.title != null) ...<Widget>[
            Row(
              children: <Widget>[
                const SukoonSeedDot(),
                const SizedBox(width: SukoonSpacing.xs),
                Expanded(
                  child: Text(
                    widget.schema.title!,
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: SukoonSpacing.md),
          ],
          _progress(context, scheme, reduceMotion),
          const SizedBox(height: SukoonSpacing.lg),
          AnimatedSwitcher(
            duration: reduceMotion ? Duration.zero : SukoonMotion.travel,
            switchInCurve: SukoonMotion.travelCurve,
            switchOutCurve: SukoonMotion.travelCurve,
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.04),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Column(
              key: ValueKey<int>(_stepIndex),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                for (final SukoonFormField field
                    in _steps[_stepIndex]) ...<Widget>[
                  _field(context, field, scheme),
                  const SizedBox(height: SukoonSpacing.md),
                ],
              ],
            ),
          ),
          const SizedBox(height: SukoonSpacing.xs),
          Row(
            children: <Widget>[
              if (_stepIndex > 0) ...<Widget>[
                OutlinedButton(
                  onPressed: () => setState(() => _stepIndex--),
                  child: Text(widget.backLabel),
                ),
                const SizedBox(width: SukoonSpacing.sm),
              ],
              Expanded(
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(SukoonSpacing.touch + 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(SukoonRadius.md),
                    ),
                  ),
                  onPressed: _next,
                  child: Text(
                    _isLastStep ? widget.submitLabel : widget.nextLabel,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Seed-style progress: a calm track, a sage→gold fill, and the
  /// golden seed dot riding the leading edge.
  Widget _progress(
    BuildContext context,
    ColorScheme scheme,
    bool reduceMotion,
  ) {
    final double fraction = (_stepIndex + 1) / _steps.length;
    return Semantics(
      label: 'الخطوة ${_stepIndex + 1} من ${_steps.length}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Text(
                'الخطوة ${_stepIndex + 1} من ${_steps.length}',
                style: context.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                '${(fraction * 100).round()}٪',
                style: context.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: SukoonSpacing.xs),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final double width = constraints.maxWidth;
              return Stack(
                clipBehavior: Clip.none,
                children: <Widget>[
                  Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(SukoonRadius.pill),
                    ),
                  ),
                  AnimatedContainer(
                    duration: reduceMotion
                        ? Duration.zero
                        : SukoonMotion.travel,
                    curve: SukoonMotion.travelCurve,
                    height: 8,
                    width: width * fraction,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: <Color>[scheme.primary, scheme.tertiary],
                      ),
                      borderRadius: BorderRadius.circular(SukoonRadius.pill),
                    ),
                  ),
                  AnimatedPositionedDirectional(
                    duration: reduceMotion
                        ? Duration.zero
                        : SukoonMotion.travel,
                    curve: SukoonMotion.travelCurve,
                    start: (width * fraction - 7).clamp(0.0, width - 14),
                    top: -3,
                    child: SukoonSeedDot(size: 14, color: scheme.tertiary),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _label(BuildContext context, SukoonFormField field) {
    return Padding(
      padding: const EdgeInsets.only(bottom: SukoonSpacing.xs),
      child: Row(
        children: <Widget>[
          Text(
            field.label,
            style: context.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          if (field.required)
            Text(
              ' *',
              style: TextStyle(
                color: context.colors.tertiary,
                fontWeight: FontWeight.w800,
              ),
            ),
        ],
      ),
    );
  }

  Widget _errorText(BuildContext context, SukoonFormField field) {
    final String? error = _errors[field.id];
    if (error == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: SukoonSpacing.xxs),
      child: Text(
        error,
        style: context.textTheme.bodySmall?.copyWith(
          color: context.colors.error,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _field(
    BuildContext context,
    SukoonFormField field,
    ColorScheme scheme,
  ) {
    final Widget input = switch (field.type) {
      SukoonFieldType.text ||
      SukoonFieldType.email ||
      SukoonFieldType.phone ||
      SukoonFieldType.password ||
      SukoonFieldType.otp => _textField(context, field, scheme),
      SukoonFieldType.dropdown => _dropdown(context, field, scheme),
      SukoonFieldType.chips => _chips(context, field, scheme),
      SukoonFieldType.slider => _slider(context, field, scheme),
      SukoonFieldType.toggle => _toggle(context, field, scheme),
      SukoonFieldType.date => _date(context, field, scheme),
      SukoonFieldType.rating => _rating(context, field, scheme),
    };
    // Text fields carry their own label + error inside the decoration.
    if (field.isTextLike) return input;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _label(context, field),
        input,
        _errorText(context, field),
      ],
    );
  }

  InputDecoration _decoration(
    SukoonFormField field,
    ColorScheme scheme, {
    String? hint,
    Widget? suffixIcon,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: SukoonRadius.petalSmallFixed,
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      labelText: field.required ? '${field.label} *' : field.label,
      hintText: hint ?? field.hint,
      errorText: _errors[field.id],
      filled: true,
      fillColor: scheme.surfaceContainerLow,
      suffixIcon: suffixIcon,
      border: border(scheme.outlineVariant),
      enabledBorder: border(scheme.outlineVariant),
      focusedBorder: border(scheme.primary, 1.6),
      errorBorder: border(scheme.error),
      focusedErrorBorder: border(scheme.error, 1.6),
    );
  }

  Widget _textField(
    BuildContext context,
    SukoonFormField field,
    ColorScheme scheme,
  ) {
    final (
      TextInputType keyboard,
      List<String>? autofill,
    ) = switch (field.type) {
      SukoonFieldType.email => (
        TextInputType.emailAddress,
        <String>[AutofillHints.email],
      ),
      SukoonFieldType.phone => (
        TextInputType.phone,
        <String>[AutofillHints.telephoneNumber],
      ),
      SukoonFieldType.password => (
        TextInputType.visiblePassword,
        <String>[AutofillHints.password],
      ),
      SukoonFieldType.otp => (
        TextInputType.number,
        <String>[AutofillHints.oneTimeCode],
      ),
      _ => (TextInputType.text, null),
    };
    final bool ltr =
        field.type == SukoonFieldType.email ||
        field.type == SukoonFieldType.phone ||
        field.type == SukoonFieldType.otp;
    return TextField(
      controller: _controllers[field.id],
      keyboardType: keyboard,
      autofillHints: autofill,
      obscureText: field.type == SukoonFieldType.password,
      textDirection: ltr ? TextDirection.ltr : null,
      textAlign: ltr ? TextAlign.start : TextAlign.start,
      inputFormatters: field.type == SukoonFieldType.otp
          ? <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly]
          : null,
      decoration: _decoration(field, scheme),
      onChanged: (String value) => _setValue(field, value),
    );
  }

  Widget _dropdown(
    BuildContext context,
    SukoonFormField field,
    ColorScheme scheme,
  ) {
    final String? selected = _values[field.id] as String?;
    return InkWell(
      borderRadius: SukoonRadius.petalSmallFixed,
      onTap: () async {
        final String? picked = await showModalBottomSheet<String>(
          context: context,
          showDragHandle: true,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadiusDirectional.vertical(
              top: Radius.circular(SukoonRadius.xl),
            ),
          ),
          builder: (BuildContext sheetContext) {
            return SafeArea(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      SukoonSpacing.page,
                      SukoonSpacing.xs,
                      SukoonSpacing.page,
                      SukoonSpacing.sm,
                    ),
                    child: Text(
                      field.label,
                      style: sheetContext.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  for (final String option in field.options)
                    ListTile(
                      leading: option == selected
                          ? Icon(
                              Icons.check_circle_rounded,
                              color: scheme.primary,
                            )
                          : const SukoonSeedDot(size: 8),
                      title: Text(option),
                      onTap: () => Navigator.of(sheetContext).pop(option),
                    ),
                  const SizedBox(height: SukoonSpacing.md),
                ],
              ),
            );
          },
        );
        if (picked != null && mounted) _setValue(field, picked);
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: SukoonSpacing.touch + 6),
        padding: const EdgeInsets.symmetric(
          horizontal: SukoonSpacing.md,
          vertical: SukoonSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: SukoonRadius.petalSmallFixed,
          border: Border.all(
            color: _errors[field.id] != null
                ? scheme.error
                : scheme.outlineVariant,
          ),
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                selected ?? field.hint ?? 'اختر…',
                style: context.textTheme.bodyLarge?.copyWith(
                  color: selected == null
                      ? scheme.onSurfaceVariant
                      : scheme.onSurface,
                ),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: scheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }

  Widget _chips(
    BuildContext context,
    SukoonFormField field,
    ColorScheme scheme,
  ) {
    final String? selected = _values[field.id] as String?;
    return Wrap(
      spacing: SukoonSpacing.xs,
      runSpacing: SukoonSpacing.xs,
      children: <Widget>[
        for (final String option in field.options)
          ChoiceChip(
            label: Text(option),
            selected: selected == option,
            onSelected: (_) => _setValue(field, option),
          ),
      ],
    );
  }

  Widget _slider(
    BuildContext context,
    SukoonFormField field,
    ColorScheme scheme,
  ) {
    final double min = field.min ?? 0;
    final double max = field.max ?? 100;
    final double value = ((_values[field.id] as num?)?.toDouble() ?? min).clamp(
      min,
      max,
    );
    return Row(
      children: <Widget>[
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: (double v) => _setValue(field, v),
          ),
        ),
        Container(
          constraints: const BoxConstraints(minWidth: 52),
          padding: const EdgeInsets.symmetric(
            horizontal: SukoonSpacing.sm,
            vertical: SukoonSpacing.xxs,
          ),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(SukoonRadius.pill),
          ),
          child: Text(
            value.round().toString(),
            textAlign: TextAlign.center,
            style: context.textTheme.labelLarge?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _toggle(
    BuildContext context,
    SukoonFormField field,
    ColorScheme scheme,
  ) {
    final bool value = _values[field.id] as bool? ?? false;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: SukoonSpacing.md,
        vertical: SukoonSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: SukoonRadius.petalSmallFixed,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              field.hint ?? (value ? 'مفعّل' : 'غير مفعّل'),
              style: context.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Switch(value: value, onChanged: (bool v) => _setValue(field, v)),
        ],
      ),
    );
  }

  Widget _date(
    BuildContext context,
    SukoonFormField field,
    ColorScheme scheme,
  ) {
    final DateTime? value = _values[field.id] as DateTime?;
    final String display = value == null
        ? (field.hint ?? 'اختر التاريخ')
        : '${value.year}/${value.month.toString().padLeft(2, '0')}/'
              '${value.day.toString().padLeft(2, '0')}';
    return InkWell(
      borderRadius: SukoonRadius.petalSmallFixed,
      onTap: () async {
        final DateTime now = DateTime.now();
        final DateTime? picked = await showDatePicker(
          context: context,
          initialDate: value ?? now,
          firstDate: DateTime(1900),
          lastDate: DateTime(now.year + 10),
        );
        if (picked != null && mounted) _setValue(field, picked);
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: SukoonSpacing.touch + 6),
        padding: const EdgeInsets.symmetric(
          horizontal: SukoonSpacing.md,
          vertical: SukoonSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: SukoonRadius.petalSmallFixed,
          border: Border.all(
            color: _errors[field.id] != null
                ? scheme.error
                : scheme.outlineVariant,
          ),
        ),
        child: Row(
          children: <Widget>[
            Icon(Icons.calendar_month_rounded, color: scheme.primary),
            const SizedBox(width: SukoonSpacing.sm),
            Expanded(
              child: Text(
                display,
                style: context.textTheme.bodyLarge?.copyWith(
                  color: value == null
                      ? scheme.onSurfaceVariant
                      : scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rating(
    BuildContext context,
    SukoonFormField field,
    ColorScheme scheme,
  ) {
    final int value = (_values[field.id] as num?)?.toInt() ?? 0;
    return Row(
      children: <Widget>[
        for (int star = 1; star <= 5; star++)
          Semantics(
            button: true,
            selected: value >= star,
            label: 'تقييم $star من 5',
            child: InkWell(
              borderRadius: BorderRadius.circular(SukoonRadius.pill),
              onTap: () => _setValue(field, star),
              child: Padding(
                padding: const EdgeInsets.all(SukoonSpacing.xxs),
                child: Icon(
                  value >= star
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  size: 34,
                  color: value >= star ? scheme.tertiary : scheme.outline,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
