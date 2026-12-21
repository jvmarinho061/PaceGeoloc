import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../app_routes.dart';
import '../../../core/widgets/glass_scrim.dart';
import 'widgets/run_countdown.dart';

class RunCountdownPage extends StatelessWidget {
  const RunCountdownPage({super.key});

  static const duration = Duration(seconds: 3);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GlassScrim(
        child: RunCountdown(
          duration: duration,
          onFinished: () => context.pushReplacement(AppRoutes.run),
        ),
      ),
    );
  }
}
