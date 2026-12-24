import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/talker_flutter.dart';

void main() {
  testWidgets('a long stack can be expanded independently', (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: TalkerDataCard(
      data: TalkerError(StateError('Offline'),
          stackTrace: StackTrace.fromString(
            'package:shop/load.dart:42:8\ndart:async\npackage:flutter/widgets.dart\nframe 4\nframe 5\nframe 6\n',
          )),
      color: Colors.red,
    )));
    Color? frameColor(String line) =>
        tester.widget<Text>(find.text(line)).style?.color;
    expect(frameColor('package:shop/load.dart:42:8'),
        isNot(frameColor('dart:async')));
    expect(
        frameColor('package:flutter/widgets.dart'), frameColor('dart:async'));
    expect(find.text('frame 4'), findsOneWidget);
    expect(find.text('frame 6'), findsNothing);
    await tester.tap(find.text('Show 2 more frames'));
    await tester.pump();
    expect(find.text('frame 6'), findsOneWidget);
    await tester.tap(find.text('Show fewer frames'));
    await tester.pump();
    expect(find.text('frame 6'), findsNothing);
  });

  testWidgets('HTTP summary keeps redacted headers and JSON folded',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: TalkerDataCard(
      data: _Response(),
      color: Colors.green,
    )));
    for (final text in [
      'GET',
      '/items',
      '200',
      '124 ms',
      'Headers',
      'Response'
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    expect(find.textContaining('*****'), findsNothing);
    await tester.tap(find.text('Headers'));
    await tester.pump();
    expect(find.textContaining('*****'), findsOneWidget);
    await tester.tap(find.text('Response'));
    await tester.pump();
    expect(find.textContaining('\n  "ok": true'), findsOneWidget);
  });

  testWidgets('HTTP errors show the failure type and stack but not its text',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: TalkerDataCard(
      data: _HttpError(),
      color: Colors.red,
    )));
    expect(find.textContaining('Request failed'), findsOneWidget);
    expect(find.textContaining('SECRET'), findsNothing);
    expect(find.text('Type: StateError'), findsOneWidget);
    expect(find.text('loadItems (api.dart:42)'), findsOneWidget);
  });

  testWidgets('an exception without a message has a title even when collapsed',
      (tester) async {
    final talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    talker.handle(
        DioException(), StackTrace.fromString('loadProducts (api.dart:42)'));
    await tester.pumpWidget(MaterialApp(
      home: TalkerScreen(talker: talker, isLogsExpanded: false),
    ));
    await tester.pumpAndSettle();

    final title = find.text('DioException [connection error]');
    expect(title, findsOneWidget);
    expect(find.textContaining('The connection errored'), findsNothing);
    expect(find.textContaining('loadProducts'), findsNothing);

    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(title, findsOneWidget);
    expect(find.textContaining('DioException'), findsOneWidget);
    expect(find.text('The connection errored: offline.\nRetry later.'),
        findsOneWidget);
    expect(find.textContaining('loadProducts'), findsOneWidget);
  });

  testWidgets('a blank message falls back to the cause of an error',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: TalkerDataCard(
        data: TalkerError(StateError('No active session'), message: '  '),
        color: Colors.red,
        expanded: false,
      ),
    ));
    expect(find.text('Bad state: No active session'), findsOneWidget);
  });

  testWidgets('an explicit message takes precedence over the exception',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: TalkerDataCard(
        data:
            TalkerException(DioException(), message: 'Failed to load products'),
        color: Colors.red,
        expanded: false,
      ),
    ));
    expect(find.text('Failed to load products'), findsOneWidget);
    expect(find.textContaining('DioException'), findsNothing);
    await tester.tap(find.text('Failed to load products'));
    await tester.pumpAndSettle();
    expect(find.text(DioException().toString()), findsOneWidget);
  });

  testWidgets('a multiline failure keeps its remaining lines in the details',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: TalkerDataCard(
        data: TalkerException(Exception('Invalid response\nExpected a list')),
        color: Colors.red,
      ),
    ));
    expect(find.text('Exception: Invalid response'), findsOneWidget);
    expect(find.text('Expected a list'), findsOneWidget);
  });

  testWidgets('a failure with no description shows its type once',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: TalkerDataCard(
        data: TalkerException(EmptyException()),
        color: Colors.red,
      ),
    ));
    expect(find.text('EmptyException'), findsOneWidget);
    expect(find.byIcon(Icons.keyboard_arrow_up_rounded), findsNothing);
  });
}

class _Response extends TalkerLog {
  _Response()
      : super('/items', key: TalkerKey.httpResponse, title: 'http-response');
  @override
  String generateTextMessage(
          {TimeFormat timeFormat = TimeFormat.timeAndSeconds}) =>
      '[http-response] [GET] /items\nStatus: 200\nTime: 124 ms\nHeaders: {"Authorization":"*****"}\nData: {"ok":true}';
}

class _HttpError extends TalkerLog {
  _HttpError()
      : super(
          '/items',
          key: TalkerKey.httpError,
          title: 'http-error',
          exception: StateError('Request failed: SECRET'),
          stackTrace: StackTrace.fromString('loadItems (api.dart:42)'),
        );
  @override
  String generateTextMessage(
          {TimeFormat timeFormat = TimeFormat.timeAndSeconds}) =>
      '[http-error] [GET] /items\nStatus: 500\nMessage: Request failed';
}

class EmptyException implements Exception {
  @override
  String toString() => '';
}

// Reproduce the format of a Dio failure without a dependency on Dio.
class DioException implements Exception {
  @override
  String toString() =>
      'DioException [connection error]: The connection errored: offline.\nRetry later.';
}
