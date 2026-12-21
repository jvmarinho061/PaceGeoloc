import 'package:flutter/widgets.dart';

import '../../../core/widgets/coming_soon_page.dart';

class RunPage extends StatelessWidget {
  const RunPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const ComingSoonPage(
      title: 'Corrida',
      subtitle: 'O acompanhamento em tempo real da sua corrida chega em breve.',
    );
  }
}
