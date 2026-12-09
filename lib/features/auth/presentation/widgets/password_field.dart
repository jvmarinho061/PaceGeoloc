import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_icon.dart';
import 'auth_text_field.dart';

class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.hint,
    required this.controller,
    required this.validator,
    required this.autofillHints,
    required this.onSubmitted,
    this.helperText,
  });

  final String hint;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final Iterable<String> autofillHints;
  final VoidCallback onSubmitted;
  final String? helperText;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _isVisible = false;

  void _toggleVisibility() => setState(() => _isVisible = !_isVisible);

  @override
  Widget build(BuildContext context) {
    return AuthTextField(
      label: 'Senha',
      hint: widget.hint,
      helperText: widget.helperText,
      controller: widget.controller,
      validator: widget.validator,
      textInputAction: TextInputAction.done,
      autofillHints: widget.autofillHints,
      obscureText: !_isVisible,
      onSubmitted: widget.onSubmitted,
      suffixIcon: IconButton(
        onPressed: _toggleVisibility,
        tooltip: _isVisible ? 'Ocultar senha' : 'Mostrar senha',
        icon: AppIcon(
          AppIcons.eye,
          color: _isVisible ? AppColors.accent : null,
        ),
      ),
    );
  }
}
