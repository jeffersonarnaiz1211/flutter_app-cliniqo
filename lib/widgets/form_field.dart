import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// A text field with its label above it. Password fields get a show/hide button.
class LabeledField extends StatefulWidget {
  const LabeledField({
    super.key,
    required this.label,
    required this.controller,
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
  final TextEditingController controller;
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
  bool _show = false;

  @override
  Widget build(BuildContext context) {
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
        Text(widget.label, style: AppText.sub),
        const SizedBox(height: 5),
        TextField(
          controller: widget.controller,
          obscureText: widget.isPassword && !_show,
          enableSuggestions: !widget.isPassword,
          autocorrect: false,
          autofillHints: widget.autofillHints,
          textInputAction: widget.textInputAction,
          textCapitalization: widget.textCapitalization,
          keyboardType: widget.keyboardType,
          onSubmitted: widget.onSubmitted,
          inputFormatters: [
            if (maxLength != null) LengthLimitingTextInputFormatter(maxLength),
          ],
          decoration: InputDecoration(
            hintText: widget.hint,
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
                    onPressed: () => setState(() => _show = !_show),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
