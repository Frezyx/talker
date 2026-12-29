import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/src/controller/talker_view_controller.dart';
import 'package:talker_flutter/talker_flutter.dart';

void main() {
  late Talker talker;
  late TalkerViewController controller;

  setUp(() {
    talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    controller = TalkerViewController(talker: talker);
    addTearDown(controller.dispose);
  });

  Future<void> show(WidgetTester tester, [ScrollController? scroll]) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
      body: TalkerView(
          talker: talker, controller: controller, scrollController: scroll),
    )));
    await tester.pumpAndSettle();
  }

  for (final newestFirst in [true, false]) {
    testWidgets(
        'live updates hold the reading position (newest first: $newestFirst)',
        (tester) async {
      if (!newestFirst) controller.toggleLogOrder();
      talker.configure(settings: talker.settings.copyWith(maxHistoryItems: 50));
      for (var i = 0; i < 50; i++) {
        talker.info('Event $i');
      }
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await show(tester, scroll);
      scroll.jumpTo(900);
      await tester.pumpAndSettle();
      final before = tester.getTopLeft(find.text('Event 24'));
      talker.info('Incoming');
      talker.info('Latest');
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Event 24')), before);
      await tester.tap(find.text('2 new logs'));
      await tester.pumpAndSettle();
      expect(find.text('Latest').hitTestable(), findsOneWidget);
      expect(find.text('2 new logs'), findsNothing);
      talker.info('Following');
      await tester.pumpAndSettle();
      expect(find.text('Following').hitTestable(), findsOneWidget);
    });
  }

  testWidgets('density changes from single line to full stack via settings',
      (tester) async {
    talker.handle(Exception('Offline'),
        StackTrace.fromString('one\ntwo\nthree\nfour\nfive'));
    await show(tester);
    expect(find.text('five'), findsNothing);
    Future<void> density(String label) async {
      await tester.tap(find.byTooltip('Log settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
    }

    await density('Compact');
    expect(tester.getSize(find.byType(TalkerDataCard)).height, lessThan(40));
    await tester.tap(find.textContaining('Offline'));
    await tester.pumpAndSettle();
    expect(find.text('one'), findsOneWidget);
    await density('Detailed');
    expect(find.text('five'), findsOneWidget);
    await density('Comfortable');
    expect(find.text('five'), findsNothing);
  });

  testWidgets('intervals follow filtered rows in either order', (tester) async {
    for (final ms in [0, 80, 124]) {
      talker.logCustom(TalkerLog('Step $ms',
          time: DateTime(2026, 1, 1, 0, 0, 0, ms),
          key: ms == 80 ? TalkerKey.debug : TalkerKey.info));
    }
    await show(tester);
    expect(find.textContaining(' ms'), findsNothing);
    controller.showIntervals = true;
    await tester.pumpAndSettle();
    expect(find.textContaining('+44 ms'), findsOneWidget);
    controller.addFilterKey(TalkerKey.info);
    await tester.pumpAndSettle();
    expect(find.textContaining('+124 ms'), findsOneWidget);
    controller.toggleLogOrder();
    await tester.pumpAndSettle();
    expect(find.textContaining('+124 ms'), findsOneWidget);
  });

  testWidgets('search steps through literal matches and excludes types',
      (tester) async {
    talker.info('Item [a]');
    talker.warning('Item [A]');
    await show(tester);
    await tester.enterText(find.byType(TextField), '[a]');
    await tester.pumpAndSettle();
    expect(find.byType(TalkerDataCard), findsNWidgets(2));
    await tester.tap(find.byTooltip('Next result'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2 · Show all'), findsOneWidget);
    await tester.tap(find.byTooltip('Previous result'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2 / 2 · Show all'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Match case'));
    await tester.pumpAndSettle();
    expect(find.byType(TalkerDataCard), findsOneWidget);
    await tester.longPress(find.text('info').first);
    await tester.pumpAndSettle();
    expect(find.text('No matching logs'), findsOneWidget);
    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    expect(find.byType(TalkerDataCard), findsOneWidget);
  });

  testWidgets('only adjacent equal logs are grouped, even when filtering',
      (tester) async {
    talker.debug('Polling');
    talker.debug('Polling');
    talker.info('Polling');
    talker.debug('Polling');
    controller.addFilterKey(TalkerKey.debug);
    await show(tester);
    expect(find.text('×2'), findsOneWidget);
    expect(find.text('Polling'), findsNWidgets(2));
    expect(talker.history, hasLength(4));
    controller.toggleLogOrder();
    await tester.pumpAndSettle();
    expect(find.text('×2'), findsOneWidget);
  });
}
