/// Arabic right-to-left widgets. The app must declare the "Cairo" font.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
    this.textDirection = TextDirection.rtl,
  });

  final String label;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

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
        textDirection: textDirection,
        textAlign: TextAlign.right,
        style: const TextStyle(fontFamily: _font),
        decoration: InputDecoration(
          labelText: label,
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
