import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/src/controller/talker_view_controller.dart';
import 'package:talker_flutter/src/ui/talker_actions/talker_actions_bottom_sheet.dart';
import 'package:talker_flutter/src/ui/widgets/log_filters.dart';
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

  testWidgets('type chips wrap automatically and reset independently of search',
      (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    talker.info('Loaded [cache]');
    talker.warning('Expired [cache]');
    talker.debug('Skipped request');
    final controller = TalkerViewController(talker: talker)
      ..filter = TalkerFilter(enabledKeys: [TalkerKey.info]);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.5),
          ),
          child: child!,
        ),
        home:
            Scaffold(body: TalkerView(talker: talker, controller: controller)),
      ),
    );
    await tester.pumpAndSettle();
    Finder chip(String label) => find.descendant(
          of: find.byType(LogFilters),
          matching: find.text(label),
        );
    Rect chipBounds(String label) => tester.getRect(
          find.ancestor(of: chip(label), matching: find.byType(Ink)),
        );

    expect(find.text('Loaded [cache]'), findsOneWidget);
    expect(find.text('Expired [cache]'), findsNothing);
    final first = chipBounds('All');
    final horizontalGap = chipBounds('info').left - first.right;
    final verticalGap = chipBounds('debug').top - first.bottom;
    expect(horizontalGap, greaterThan(0));
    expect(verticalGap, horizontalGap);
    await tester.tap(chip('warning'));
    await tester.pumpAndSettle();
    expect(find.byType(TalkerDataCard), findsNWidgets(2));
    await tester.tap(chip('info'));
    await tester.pumpAndSettle();
    expect(find.text('Expired [cache]'), findsOneWidget);
    expect(find.text('Loaded [cache]'), findsNothing);

    await tester.enterText(find.byType(TextField), '[CACHE]');
    await tester.pumpAndSettle();
    await tester.tap(chip('All'));
    await tester.pumpAndSettle();
    expect(find.byType(TalkerDataCard), findsNWidgets(2));
    expect(controller.filter.searchQuery, '[CACHE]');
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.byType(TalkerDataCard), findsNWidgets(3));
    tester.view.physicalSize = const Size(812, 375);
    await tester.pumpAndSettle();
    expect(chipBounds('debug').top, chipBounds('All').top);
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

    final cardSize = tester.getSize(find
        .descendant(
          of: find.byType(TalkerDataCard),
          matching: find.byType(Material),
        )
        .first);
    expect(cardSize.width, lessThanOrEqualTo(680));
    expect(cardSize.height, lessThanOrEqualTo(56));
    expect(tester.takeException(), isNull);
  });

  testWidgets('multiline rows expand without changing adjacent entries',
      (tester) async {
    final talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    talker.info('Start sync\nBatch one');
    talker.info('Finish sync\nBatch two');
    await tester.pumpWidget(MaterialApp(
      home: TalkerScreen(talker: talker, isLogsExpanded: false),
    ));
    await tester.pumpAndSettle();
    final first = find.text('Finish sync\nBatch two');
    final second = find.text('Start sync\nBatch one');
    final collapsed = tester.getSize(first).height;
    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(tester.getSize(first).height, greaterThan(collapsed));
    expect(tester.getSize(second).height, collapsed);
    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(tester.getSize(first).height, collapsed);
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
