import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/validators.dart';
import '../theme.dart';

/// A text field with its label above it. Password fields get a show/hide
/// button. Used by Sign In, Create account and the cancel reason.
///
/// WEEK 15 - Forms: built on TextFormField so it can sit inside a Form and
/// run a validator function.
class LabeledField extends StatefulWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
    this.validator,
    this.maxLength,
    this.hint,
    this.isPassword = false,
    this.invalid = false,
    this.autofillHints,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.keyboardType,
    this.onSubmitted,
  });

  final String label;

  /// Holds the text. The screen owns it so it can read the value on submit.
  final TextEditingController controller;

  /// Returns an error message or null (see core/validators.dart).
  final Validator? validator;
  final int? maxLength;
  final String? hint;
  final bool isPassword;

  /// Draws a red outline, used when the server rejects this field.
  final bool invalid;
  final Iterable<String>? autofillHints;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onSubmitted;

  @override
  State<LabeledField> createState() => _LabeledFieldState();
}

class _LabeledFieldState extends State<LabeledField> {
  // WEEK 16 - Local state: only this field cares whether the password is
  // visible, so it is kept here with setState instead of in the shared state.
  bool _show = false;

  @override
  Widget build(BuildContext context) {
    // Red outline for errors that come back from the server.
    final red = widget.invalid
        ? OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.badFg, width: 2),
          )
        : null;
    final maxLength = widget.maxLength;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // The label sits above the box (not inside) to match the Figma design.
        Text(widget.label, style: AppText.sub),
        const SizedBox(height: 5),
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          // WEEK 15 - Validation feedback: check as soon as the student has
          // typed in the field, not before, so an empty form is not all red.
          autovalidateMode: AutovalidateMode.onUserInteraction,
          // Hide the characters unless the eye button was pressed.
          obscureText: widget.isPassword && !_show,
          // Suggestions could leak a password into the keyboard dictionary.
          enableSuggestions: !widget.isPassword,
          autocorrect: false,
          autofillHints: widget.autofillHints,
          textInputAction: widget.textInputAction,
          textCapitalization: widget.textCapitalization,
          keyboardType: widget.keyboardType,
          onFieldSubmitted: widget.onSubmitted,
          // Stops typing at the server's limit instead of failing later.
          inputFormatters: [
            if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
          ],
          decoration: InputDecoration(
            hintText: widget.hint,
            // Hides the "0/40" counter that maxLength would add.
            counterText: '',
            enabledBorder: red,
            focusedBorder: red,
            suffixIcon: widget.isPassword
                ? IconButton(
                    tooltip: _show ? 'Hide password' : 'Show password',
                    icon: Icon(
                      _show
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: AppColors.muted,
                    ),
                    // WEEK 16 - setState tells Flutter to rebuild with the
                    // new value of _show.
                    onPressed: () => setState(() => _show = !_show),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
