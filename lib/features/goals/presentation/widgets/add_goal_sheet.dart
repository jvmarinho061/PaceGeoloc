import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/goal_period.dart';
import '../goal_labels.dart';
import 'goal_distance_form.dart';
import 'goal_period_options.dart';
import 'goal_sheet_header.dart';

typedef SaveGoal = Future<void> Function(GoalPeriod period, double targetKm);

class AddGoalSheet extends StatefulWidget {
  const AddGoalSheet({
    super.key,
    required this.targetsKm,
    required this.onSave,
  });

  final Map<GoalPeriod, double> targetsKm;
  final SaveGoal onSave;

  static Future<void> show(
    BuildContext context, {
    required Map<GoalPeriod, double> targetsKm,
    required SaveGoal onSave,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      // Cobre também a barra inferior.
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: AppColors.surfaceHighlightDivider),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => AddGoalSheet(targetsKm: targetsKm, onSave: onSave),
    );
  }

  @override
  State<AddGoalSheet> createState() => _AddGoalSheetState();
}

class _AddGoalSheetState extends State<AddGoalSheet> {
  static const _stepDuration = Duration(milliseconds: 200);

  GoalPeriod? _period;

  Future<void> _save(GoalPeriod period, double targetKm) async {
    await widget.onSave(period, targetKm);
    // Se o painel já foi dispensado, um pop fecharia a tela de baixo.
    if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final period = _period;
    final targetKm = widget.targetsKm[period];

    return _KeyboardPadding(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppInsets.pageHorizontal,
          10,
          AppInsets.pageHorizontal,
          AppSpacing.xxl,
        ),
        child: AnimatedSize(
          duration: _stepDuration,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.md,
            children: [
              const _Handle(),
              if (period == null) ...[
                const GoalSheetHeader(
                  eyebrow: 'NOVA META',
                  title: 'Qual meta você gostaria de adicionar?',
                  description: 'Escolha o período da sua meta de distância.',
                ),
                GoalPeriodOptions(
                  onSelected: (selected) => setState(() => _period = selected),
                ),
              ] else ...[
                GoalSheetHeader(
                  eyebrow: targetKm == null ? 'NOVA META' : 'EDITAR META',
                  title: period.title,
                  description: period.description,
                ),
                GoalDistanceForm(
                  initialKm: targetKm,
                  onSubmit: (value) => _save(period, value),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _KeyboardPadding extends StatelessWidget {
  const _KeyboardPadding({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(top: false, child: child),
    );
  }
}

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 34,
        height: 4,
        decoration: BoxDecoration(
          color: AppColors.sheetHandle,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
