import 'package:flutter/widgets.dart';

import '../../../core/widgets/coming_soon_page.dart';

class ActivityPage extends StatelessWidget {
  const ActivityPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonPage(
      title: 'Atividade',
      subtitle: 'Acompanhe o histórico das suas corridas.',
    );
  }
}
