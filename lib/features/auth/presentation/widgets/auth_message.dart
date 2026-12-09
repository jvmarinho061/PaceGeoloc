import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_text_styles.dart';

class AuthMessage extends StatelessWidget {
  const AuthMessage(this.text, {super.key, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Semantics(
        liveRegion: true,
        child: Text(text, style: AppTextStyles.body.copyWith(color: color)),
      ),
    );
  }
}
