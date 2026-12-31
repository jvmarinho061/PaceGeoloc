import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project/app.dart';
import 'package:project/core/widgets/app_navigation_bar.dart';
import 'package:project/features/activity/activity_providers.dart';
import 'package:project/features/activity/presentation/activity_page.dart';
import 'package:project/features/auth/auth_providers.dart';
import 'package:project/features/auth/domain/auth_user.dart';
import 'package:project/features/home/presentation/home_page.dart';
import 'package:project/features/profile/presentation/profile_page.dart';

import 'features/activity/fake_activity_repository.dart';

void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authSessionProvider.overrideWithValue(
            const AsyncData(AuthUser(id: 'marina')),
          ),
          // A aba Atividade não pode depender do banco.
          activityRepositoryProvider.overrideWithValue(
            FakeActivityRepository(),
          ),
        ],
        child: const PaceApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder tab(String label) => find.descendant(
    of: find.byType(AppNavigationBar),
    matching: find.text(label),
  );

  AppDestination selectedTab(WidgetTester tester) =>
      tester.widget<AppNavigationBar>(find.byType(AppNavigationBar)).selected;

  testWidgets('começa na aba Início', (tester) async {
    await pumpApp(tester);

    expect(find.byType(HomePage), findsOneWidget);
    expect(selectedTab(tester), AppDestination.home);
  });

  testWidgets('troca de aba ao tocar na barra inferior', (tester) async {
    await pumpApp(tester);

    await tester.tap(tab('Perfil'));
    await tester.pumpAndSettle();

    expect(find.byType(ProfilePage), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
    expect(selectedTab(tester), AppDestination.profile);

    await tester.tap(tab('Início'));
    await tester.pumpAndSettle();

    expect(find.byType(HomePage), findsOneWidget);
    expect(selectedTab(tester), AppDestination.home);
  });

  testWidgets('troca de aba ao arrastar para o lado', (tester) async {
    await pumpApp(tester);

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();

    expect(find.byType(ActivityPage), findsOneWidget);
    expect(find.text('Histórico de corridas'), findsOneWidget);
    expect(selectedTab(tester), AppDestination.activity);
  });

  testWidgets('marca a aba selecionada para leitores de tela', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);

    await tester.tap(tab('Metas'));
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(
        find.descendant(
          of: find.byType(AppNavigationBar),
          matching: find.bySemanticsLabel('Metas'),
        ),
      ),
      isSemantics(label: 'Metas', isButton: true, isSelected: true),
    );
    semantics.dispose();
  });
}
