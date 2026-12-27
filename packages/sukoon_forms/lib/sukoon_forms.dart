/// Sukoon Forms (v73) — form_builder + phone_form_field + formz
/// with Arabic validators from core SukoonValidators.
library;

import 'package:material_ui/material_ui.dart' as mui;
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:formz/formz.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:sukoon_ui/sukoon_ui.dart'
    hide InputDecoration, OutlineInputBorder;

const sukoonFormsVersion = '73.0.0';

/// Egyptian phone input (default +20) in Sukoon calm styling.
class SukoonPhoneField extends StatelessWidget {
  const SukoonPhoneField({
    super.key,
    this.controller,
    this.world = SukoonHueWorld.sage,
    this.onChanged,
  });
  final PhoneController? controller;
  final SukoonHueWorld world;
  final void Function(PhoneNumber)? onChanged;

  @override
  Widget build(BuildContext context) {
    return PhoneFormField(
      controller: controller,
      initialValue: controller == null
          ? const PhoneNumber(isoCode: IsoCode.EG, nsn: '')
          : null,
      countrySelectorNavigator: const CountrySelectorNavigator.page(),
      decoration: mui.InputDecoration(
        labelText: 'رقم الموبايل',
        filled: true,
        fillColor: world.tint.withValues(alpha: 0.4),
        border: mui.OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
      validator: PhoneValidator.validMobile(context),
      onChanged: onChanged,
    );
  }
}

/// formz input wrapping core Arabic email validation.
class SukoonEmailInput extends FormzInput<String, String> {
  const SukoonEmailInput.pure() : super.pure('');
  const SukoonEmailInput.dirty([super.value = '']) : super.dirty();
  @override
  String? validator(String value) => SukoonValidators.email(value);
}

/// formz input wrapping Egyptian mobile validation.
class SukoonEgyptianPhoneInput extends FormzInput<String, String> {
  const SukoonEgyptianPhoneInput.pure() : super.pure('');
  const SukoonEgyptianPhoneInput.dirty([super.value = '']) : super.dirty();
  @override
  String? validator(String value) =>
      SukoonValidators.egyptianMobile(value);
}

/// Calm text field bound to FormBuilder with Arabic error text.
class SukoonFormTextField extends StatelessWidget {
  const SukoonFormTextField({
    super.key,
    required this.name,
    required this.label,
    this.validator,
    this.keyboardType,
    this.world = SukoonHueWorld.sage,
  });
  final String name;
  final String label;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final SukoonHueWorld world;

  @override
  Widget build(BuildContext context) {
    return FormBuilderTextField(
      name: name,
      keyboardType: keyboardType,
      validator: validator,
      decoration: mui.InputDecoration(
        labelText: label,
        filled: true,
        fillColor: world.tint.withValues(alpha: 0.4),
        border: mui.OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
