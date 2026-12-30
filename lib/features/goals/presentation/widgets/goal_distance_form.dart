import 'package:material_ui/material_ui.dart';

import '../../../../core/formatters/run_formatter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../goal_distance_input.dart';

class GoalDistanceForm extends StatefulWidget {
  const GoalDistanceForm({super.key, this.initialKm, required this.onSubmit});

  final double? initialKm;
  final Future<void> Function(double targetKm) onSubmit;

  @override
  State<GoalDistanceForm> createState() => _GoalDistanceFormState();
}

class _GoalDistanceFormState extends State<GoalDistanceForm> {
  late final _controller = TextEditingController(
    text: switch (widget.initialKm) {
      final km? => RunFormatter.kilometers(km),
      null => '',
    },
  );
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;

    final targetKm = GoalDistanceInput.parse(_controller.text);
    if (targetKm == null) {
      setState(() => _error = 'Informe uma distância maior que zero.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSubmit(targetKm);
    } on Exception {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Não foi possível salvar a meta.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: const BorderSide(color: AppColors.surfaceHighlightDivider),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        TextField(
          controller: _controller,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          inputFormatters: [GoalDistanceInput.formatter],
          onSubmitted: (_) => _submit(),
          style: AppTextStyles.input,
          decoration: InputDecoration(
            labelText: 'Distância',
            suffixText: 'km',
            errorText: _error,
            errorMaxLines: 2,
            filled: true,
            fillColor: AppColors.surfaceRaised,
            enabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: const BorderSide(color: AppColors.accent),
            ),
          ),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.onAccent,
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          child: const Text('Salvar meta', style: AppTextStyles.buttonMedium),
        ),
      ],
    );
  }
}
