import 'package:flutter/widgets.dart';

class AuthPageLayout extends StatelessWidget {
  const AuthPageLayout({
    super.key,
    required this.padding,
    required this.child,
    required this.footer,
  });

  final EdgeInsetsGeometry padding;
  final Widget child;
  final Widget footer;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SizedBox.shrink(),
              Padding(padding: padding, child: child),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                child: footer,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
