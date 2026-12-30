/// Arabic right-to-left widgets. The app must declare the "Cairo" font.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iraq_kit/iraq_kit.dart';
import 'package:iraqi_tafqeet/iraqi_tafqeet.dart';

export 'package:iraq_kit/iraq_kit.dart' show IraqiOperator, IraqiPhone;

const _font = 'Cairo';

/// Text field with right-to-left layout and an Arabic label.
class ArabicTextField extends StatelessWidget {
  const ArabicTextField({
    super.key,
    required this.label,
    this.controller,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.onChanged,
    this.helperText,
    this.textDirection = TextDirection.rtl,
  });

  final String label;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final ValueChanged<String>? onChanged;
  final String? helperText;

  /// Direction of the typed text. Use ltr for numbers.
  final TextDirection textDirection;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        onChanged: onChanged,
        textDirection: textDirection,
        textAlign: TextAlign.right,
        style: const TextStyle(fontFamily: _font),
        decoration: InputDecoration(
          labelText: label,
          helperText: helperText,
          helperMaxLines: 3,
          helperStyle: const TextStyle(fontFamily: _font),
          labelStyle: const TextStyle(fontFamily: _font),
          errorStyle: const TextStyle(fontFamily: _font),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}

/// Full-width primary button with a loading state.
class ArabicButton extends StatelessWidget {
  const ArabicButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        onPressed: loading ? null : onPressed,
        child: loading
            ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Text(
                label,
                textDirection: TextDirection.rtl,
                style: const TextStyle(fontFamily: _font),
              ),
      ),
    );
  }
}

/// Field for an Iraqi mobile number. Accepts Arabic or Western digits.
class IraqiPhoneField extends StatelessWidget {
  const IraqiPhoneField({
    super.key,
    this.label = 'رقم الموبايل',
    this.errorText = 'اكتب رقم موبايل عراقي صحيح',
    this.controller,
    this.onChanged,
  });

  final String label;
  final String errorText;
  final TextEditingController? controller;

  /// Called with null while the number is not valid.
  final ValueChanged<IraqiPhone?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return ArabicTextField(
      label: label,
      controller: controller,
      keyboardType: TextInputType.phone,
      textDirection: TextDirection.ltr,
      validator: (v) => IraqiPhone.tryParse(v ?? '') == null ? errorText : null,
      onChanged: (v) => onChanged?.call(IraqiPhone.tryParse(v)),
    );
  }
}

/// Keeps only digits and adds thousands separators.
class IqdInputFormatter extends TextInputFormatter {
  static final _notDigit = RegExp('[^0-9]');

  String _digits(String s) => toWesternDigits(s).replaceAll(_notDigit, '');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = _digits(newValue.text);
    if (digits.isEmpty) return TextEditingValue.empty;
    if (digits.length > maxAmount.toString().length) return oldValue;
    final text = formatIqd(int.parse(digits), symbol: '');

    // Keep the cursor after the same number of digits.
    final end = newValue.selection.end.clamp(0, newValue.text.length);
    var before = _digits(newValue.text.substring(0, end)).length;
    before -= digits.length - int.parse(digits).toString().length;
    var offset = 0;
    while (before > 0 && offset < text.length) {
      if (text[offset] != ',') before--;
      offset++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}

/// Amount field in Iraqi dinars that shows the amount in Arabic words.
class IqdAmountField extends StatefulWidget {
  const IqdAmountField({
    super.key,
    this.label = 'المبلغ بالدينار',
    this.errorText = 'اكتب المبلغ',
    this.onChanged,
  });

  final String label;
  final String errorText;

  /// Called with null when the field is empty.
  final ValueChanged<int?>? onChanged;

  @override
  State<IqdAmountField> createState() => _IqdAmountFieldState();
}

class _IqdAmountFieldState extends State<IqdAmountField> {
  int? _amount;

  @override
  Widget build(BuildContext context) {
    final amount = _amount;
    return ArabicTextField(
      label: widget.label,
      keyboardType: TextInputType.number,
      textDirection: TextDirection.ltr,
      inputFormatters: [IqdInputFormatter()],
      helperText: amount == null ? null : tafqeetIqd(amount, receipt: true),
      validator: (v) => (v ?? '').isEmpty ? widget.errorText : null,
      onChanged: (v) {
        final value = int.tryParse(v.replaceAll(',', ''));
        setState(() => _amount = value);
        widget.onChanged?.call(value);
      },
    );
  }
}
