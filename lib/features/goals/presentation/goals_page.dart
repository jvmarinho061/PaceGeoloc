import 'package:flutter/widgets.dart';

import '../../../core/widgets/coming_soon_page.dart';

class GoalsPage extends StatelessWidget {
  const GoalsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonPage(
      title: 'Metas',
      subtitle: 'Defina e acompanhe seus objetivos.',
    );
  }
}
