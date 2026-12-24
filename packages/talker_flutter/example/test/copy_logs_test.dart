import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/src/ui/talker_monitor/talker_monitor_typed_logs_screen.dart';
import 'package:talker_flutter/talker_flutter.dart';

const _logsFailure =
    'Could not copy logs, they may be too large. Try "Share logs file"';
const _itemFailure = 'Could not copy the log item, it may be too large';

typedef _Case = ({
  String name,
  bool monitor,
  String? action,
  String success,
  String failure,
});

const List<_Case> _cases = [
  (
    name: 'all logs',
    monitor: false,
    action: 'Copy all logs',
    success: 'All logs copied in buffer',
    failure: _logsFailure,
  ),
  (
    name: 'filtered logs',
    monitor: false,
    action: 'Copy filtered logs',
    success: 'All filtered logs copied in buffer',
    failure: _logsFailure,
  ),
  (
    name: 'log item',
    monitor: false,
    action: null,
    success: 'Log item is copied in clipboard',
    failure: _itemFailure,
  ),
  (
    name: 'monitor log item',
    monitor: true,
    action: null,
    success: 'Log item is copied in clipboard',
    failure: _itemFailure,
  ),
];

void main() {
  late Talker talker;
  late Completer<void> reply;
  late List<String> written;

  final tooLarge = PlatformException(
    code: 'error',
    message:
        'android.os.TransactionTooLargeException: data parcel size 3366808 bytes',
  );

  setUp(() {
    talker = Talker(settings: TalkerSettings(useConsoleLogs: false))
      ..info('Payload');
    written = [];
  });

  Future<void> copy(WidgetTester tester, _Case target, {String? search}) async {
    reply = Completer<void>();
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        written.add((call.arguments as Map)['text'] as String);
        await reply.future;
      }
      return null;
    });
    addTearDown(() =>
        messenger.setMockMethodCallHandler(SystemChannels.platform, null));

    await tester
        .pumpWidget(const MaterialApp(home: Scaffold(body: Text('Home'))));
    tester.state<NavigatorState>(find.byType(Navigator)).push(
          MaterialPageRoute<void>(
            builder: (_) => target.monitor
                ? TalkerMonitorTypedLogsScreen(
                    exceptions: talker.history,
                    theme: const TalkerScreenTheme(),
                    typeName: 'Infos',
                  )
                : TalkerScreen(talker: talker),
          ),
        );
    await tester.pumpAndSettle();
    if (search != null) {
      await tester.enterText(find.byType(TextField), search);
      await tester.pumpAndSettle();
    }

    final action = target.action;
    if (action == null) {
      await tester.tap(find.byTooltip('Copy log'));
    } else {
      await tester.tap(find.byTooltip('More log actions'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(action));
    }
    await tester.pumpAndSettle();
    expect(written.single, contains('Payload'));
    expect(find.text('Talker Actions'), findsNothing);
  }

  for (final (target, copiesHidden) in [
    (_cases[0], true),
    (_cases[1], false)
  ]) {
    testWidgets('${target.name}: hidden logs copied: $copiesHidden',
        (tester) async {
      talker.info('Noise');
      await copy(tester, target, search: 'Payload');
      expect(written.single.contains('Noise'), copiesHidden);
    });
  }

  for (final target in _cases) {
    testWidgets('${target.name}: success is shown once the copy is done',
        (tester) async {
      await copy(tester, target);
      expect(find.byType(SnackBar), findsNothing);
      reply.complete();
      await tester.pumpAndSettle();
      expect(find.text(target.success), findsOneWidget);
    });

    testWidgets('${target.name}: a failed copy is reported', (tester) async {
      await copy(tester, target);
      reply.completeError(tooLarge);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(target.success), findsNothing);
      expect(find.text(target.failure), findsOneWidget);
    });

    testWidgets('${target.name}: leaving while copying is safe',
        (tester) async {
      await copy(tester, target);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      reply.completeError(tooLarge);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('Home'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });
  }
}
