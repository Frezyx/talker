import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/src/controller/talker_view_controller.dart';
import 'package:talker_flutter/src/ui/talker_actions/talker_actions_bottom_sheet.dart';
import 'package:talker_flutter/src/ui/widgets/base_card.dart';
import 'package:talker_flutter/src/ui/widgets/talker_view_appbar.dart';
import 'package:talker_flutter/talker_flutter.dart';

void main() {
  test('TalkerScreenTheme accepts material_ui ThemeData', () {
    final materialTheme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
    );

    final talkerTheme = TalkerScreenTheme.fromTheme(materialTheme);

    expect(talkerTheme.backgroundColor, materialTheme.colorScheme.surface);
    expect(talkerTheme.textColor, materialTheme.colorScheme.onSurface);
  });

  testWidgets('log filter buttons work inside material_ui MaterialApp', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final talker = Talker(
      filter: TalkerFilter(enabledKeys: [TalkerKey.info]),
    );
    final controller = TalkerViewController(talker: talker);
    addTearDown(controller.dispose);
    final selectedStates = <bool>[];

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.5),
          ),
          child: child!,
        ),
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              TalkerViewAppBar(
                title: 'Logs',
                leading: null,
                talker: talker,
                talkerTheme: const TalkerScreenTheme(),
                controller: controller,
                keys: const [TalkerKey.info],
                uniqKeys: const [TalkerKey.info],
                onMonitorTap: () {},
                onSettingsTap: () {},
                onActionsTap: () {},
                onToggleKey: (_, selected) => selectedStates.add(selected),
              ),
              const SliverFillRemaining(child: SizedBox()),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('info'));
    await tester.pump();
    expect(selectedStates, [false]);

    await tester.tap(find.text('info'));
    await tester.pump();
    expect(selectedStates, [false, true]);

    tester.view.physicalSize = const Size(812, 375);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('log card stays usable with large text on a narrow screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    var copied = false;

    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.5),
          ),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            child: TalkerDataCard(
              data: TalkerLog(
                'A longer message that should remain readable when the text size grows',
                title: 'A long log category title',
              ),
              color: Colors.orange,
              expanded: false,
              onCopyTap: () => copied = true,
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('Copy log'));
    expect(copied, isTrue);
    await tester.tap(find.text('A long log category title'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.keyboard_arrow_up_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('short log card stays compact on a wide screen', (tester) async {
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: TalkerDataCard(
              data: TalkerLog('Short message', title: 'info'),
              color: Colors.blue,
              expanded: false,
              onCopyTap: () {},
            ),
          ),
        ),
      ),
    );

    final cardSize = tester.getSize(find.byType(TalkerBaseCard));
    expect(cardSize.width, lessThanOrEqualTo(680));
    expect(cardSize.height, lessThan(100));
    expect(tester.takeException(), isNull);
  });

  testWidgets('log actions show visible Material tiles without assertions', (
    tester,
  ) async {
    var actionCalled = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                builder: (context) => TalkerActionsBottomSheet(
                  talkerScreenTheme: const TalkerScreenTheme(),
                  actions: [
                    TalkerActionItem(
                      title: 'Copy all logs',
                      icon: Icons.copy_rounded,
                      onTap: () => actionCalled = true,
                    ),
                  ],
                ),
              ),
              child: const Text('Open actions'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open actions'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Copy all logs'));
    await tester.pumpAndSettle();
    expect(actionCalled, isTrue);
    expect(tester.takeException(), isNull);
  });
}
