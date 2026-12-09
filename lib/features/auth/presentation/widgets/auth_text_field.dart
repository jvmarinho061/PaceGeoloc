import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    this.fieldKey,
    required this.label,
    required this.hint,
    required this.controller,
    required this.validator,
    required this.textInputAction,
    required this.autofillHints,
    this.helperText,
    this.keyboardType,
    this.obscureText = false,
    this.suffixIcon,
    this.onSubmitted,
  });

  final Key? fieldKey;
  final String label;
  final String hint;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final TextInputAction textInputAction;
  final Iterable<String> autofillHints;
  final String? helperText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final Widget? suffixIcon;
  final VoidCallback? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final helperText = this.helperText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: AppTextStyles.input.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Semantics(
          label: label,
          hint: helperText,
          child: TextFormField(
            key: fieldKey,
            controller: controller,
            validator: validator,
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            autofillHints: autofillHints,
            obscureText: obscureText,
            autocorrect: false,
            enableSuggestions: false,
            onFieldSubmitted: (_) => onSubmitted?.call(),
            style: AppTextStyles.input,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: AppTextStyles.input.copyWith(
                color: AppColors.textSecondary,
              ),
              errorStyle: AppTextStyles.inputError,
              errorMaxLines: 2,
              isDense: true,
              filled: true,
              fillColor: AppColors.surface,
              contentPadding: const EdgeInsets.all(15),
              suffixIcon: suffixIcon,
              suffixIconConstraints: const BoxConstraints.tightFor(width: 50),
              enabledBorder: _border(AppColors.surfaceHighlightBorder),
              focusedBorder: _border(AppColors.accent),
              errorBorder: _border(AppColors.error),
              focusedErrorBorder: _border(AppColors.error),
            ),
          ),
        ),
        if (helperText != null)
          ExcludeSemantics(
            child: Text(helperText, style: AppTextStyles.inputHelper),
          ),
      ],
    );
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderSide: BorderSide(color: color),
    borderRadius: BorderRadius.circular(12),
    gapPadding: 0,
  );
}
