import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'core/widgets/app_navigation_bar.dart';

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.navigationShell,
    required this.children,
  });

  final StatefulNavigationShell navigationShell;
  final List<Widget> children;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const _slideDuration = Duration(milliseconds: 320);

  late final _pageController = PageController(
    initialPage: widget.navigationShell.currentIndex,
  );

  int get _currentIndex => widget.navigationShell.currentIndex;

  @override
  void didUpdateWidget(AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Depois de um arrasto a página já está no lugar; só o toque precisa
    // animar.
    if (!_pageController.hasClients) return;
    final page = _pageController.page?.round();
    if (page != _currentIndex) {
      _pageController.animateToPage(
        _currentIndex,
        duration: _slideDuration,
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _select(AppDestination destination) {
    widget.navigationShell.goBranch(
      destination.index,
      // Tocar de novo na aba atual volta ao início dela.
      initialLocation: destination.index == _currentIndex,
    );
  }

  void _onPageChanged(int index) {
    if (index != _currentIndex) widget.navigationShell.goBranch(index);
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: PageView(
          controller: _pageController,
          onPageChanged: _onPageChanged,
          children: [
            for (final child in widget.children) _KeepAlive(child: child),
          ],
        ),
        bottomNavigationBar: AppNavigationBar(
          selected: AppDestination.values[_currentIndex],
          onSelected: _select,
        ),
      ),
    );
  }
}

/// Mantém o navigator e a rolagem de cada aba quando ela sai da tela.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child});

  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
