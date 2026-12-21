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

  Future<void> show(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
      body: TalkerView(talker: talker, controller: controller),
    )));
    await tester.pumpAndSettle();
  }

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
