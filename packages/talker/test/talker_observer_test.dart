import 'package:talker/talker.dart';
import 'package:test/test.dart';

final _logsStore = <TalkerData>[];
final _errorsStore = <TalkerError>[];
final _exceptionsStore = <TalkerException>[];

class MockTalkerObserver extends TalkerObserver {
  @override
  void onError(TalkerError err) => _errorsStore.add(err);

  @override
  void onException(TalkerException e) => _exceptionsStore.add(e);

  @override
  void onLog(TalkerData log) => _logsStore.add(log);
}

class _ReentrantObserver extends TalkerObserver {
  Talker? talker;

  @override
  void onError(TalkerError err) => talker?.info('inner');
}

void main() {
  group('TalkerObserver', () {
    final mockObserver = MockTalkerObserver();

    setUp(() {
      _logsStore.clear();
      _errorsStore.clear();
      _exceptionsStore.clear();
    });
    test('onError', () {
      mockObserver.onError.call(TalkerError(ArgumentError()));
      expect(_errorsStore, isNotEmpty);
      expect(_logsStore, isEmpty);
      expect(_exceptionsStore, isEmpty);
    });

    test('onException', () {
      mockObserver.onException.call(TalkerException(Exception()));
      expect(_errorsStore, isEmpty);
      expect(_logsStore, isEmpty);
      expect(_exceptionsStore, isNotEmpty);
    });

    test('onLog', () {
      mockObserver.onLog.call(TalkerLog('msg'));
      expect(_errorsStore, isEmpty);
      expect(_logsStore, isNotEmpty);
      expect(_exceptionsStore, isEmpty);
    });
  });

  group('Test observer\'s log method invoked with the correct log', () {
    late Talker talker;
    final mockObserver = MockTalkerObserver();

    setUp(() {
      talker = Talker(observer: mockObserver);
      talker.cleanHistory();
      _logsStore.clear();
      _errorsStore.clear();
      _exceptionsStore.clear();
    });

    test('info method logs correct message, exception, and stack trace', () {
      final exception = "Test exception";
      final stack = StackTrace.fromString('Test stack');
      final logMessage = 'log';
      talker.info(logMessage, exception, stack);

      expect(_logsStore.last.message, equals(logMessage));
      expect(_logsStore.last.exception.toString(), equals(exception));
      expect(_logsStore.last.stackTrace, equals(stack));

      expect(_logsStore, isNotEmpty);
      expect(_errorsStore, isEmpty);
      expect(_exceptionsStore, isEmpty);
    });

    test('error method logs correct message, exception, and stack trace', () {
      final exception = "Test exception";
      final stack = StackTrace.fromString("Test stack");
      final logMessage = 'log';
      talker.error(logMessage, exception, stack);

      expect(_errorsStore.last.message, equals(logMessage));
      expect(_errorsStore.last.exception.toString(), equals(exception));
      expect(_errorsStore.last.stackTrace, equals(stack));

      expect(_logsStore, isEmpty);
      expect(_errorsStore, isNotEmpty);
      expect(_exceptionsStore, isEmpty);
    });

    test('verbose method logs correct message, exception, and stack trace', () {
      final exception = "Test exception";
      final stack = StackTrace.fromString("Test stack");
      final logMessage = 'log';
      talker.verbose(logMessage, exception, stack);

      expect(_logsStore.last.message, equals(logMessage));
      expect(_logsStore.last.exception.toString(), equals(exception));
      expect(_logsStore.last.stackTrace, equals(stack));

      expect(_logsStore, isNotEmpty);
      expect(_errorsStore, isEmpty);
      expect(_exceptionsStore, isEmpty);
    });

    test('warning method logs correct message, exception, and stack trace', () {
      final exception = "Test exception";
      final stack = StackTrace.fromString("Test stack");
      final logMessage = 'log';
      talker.warning(logMessage, exception, stack);

      expect(_logsStore.last.message, equals(logMessage));
      expect(_logsStore.last.exception.toString(), equals(exception));
      expect(_logsStore.last.stackTrace, equals(stack));

      expect(_logsStore, isNotEmpty);
      expect(_errorsStore, isEmpty);
      expect(_exceptionsStore, isEmpty);
    });

    test('debug method logs correct message, exception, and stack trace', () {
      final exception = "Test exception";
      final stack = StackTrace.fromString("Test stack");
      final logMessage = 'log';
      talker.debug(logMessage, exception, stack);

      expect(_logsStore.last.message, equals(logMessage));
      expect(_logsStore.last.exception.toString(), equals(exception));
      expect(_logsStore.last.stackTrace, equals(stack));

      expect(_logsStore, isNotEmpty);
      expect(_errorsStore, isEmpty);
      expect(_exceptionsStore, isEmpty);
    });

    test('critical method logs correct message, exception, and stack trace',
        () {
      final exception = "Test exception";
      final stack = StackTrace.fromString("Test stack");
      final logMessage = 'log';
      talker.critical(logMessage, exception, stack);

      expect(_errorsStore.last.message, equals(logMessage));
      expect(_errorsStore.last.exception.toString(), equals(exception));
      expect(_errorsStore.last.stackTrace, equals(stack));

      expect(_logsStore, isEmpty);
      expect(_errorsStore, isNotEmpty);
      expect(_exceptionsStore, isEmpty);
    });

    test('error method with an Error routes to onError', () {
      final error = ArgumentError('bad argument');
      final stack = StackTrace.fromString('Test stack');
      talker.error('log', error, stack);

      expect(_errorsStore.last.error.toString(), equals(error.toString()));
      expect(_errorsStore.last.generateTextMessage(), contains('log'));
      expect(_errorsStore.last.stackTrace, equals(stack));

      expect(_errorsStore, isNotEmpty);
      expect(_logsStore, isEmpty);
      expect(_exceptionsStore, isEmpty);
    });

    test('error method with an Exception routes to onException', () {
      final exception = Exception('boom');
      final stack = StackTrace.fromString('Test stack');
      talker.error('log', exception, stack);

      expect(_exceptionsStore.last.exception, equals(exception));
      expect(_exceptionsStore.last.message, equals('log'));
      expect(_exceptionsStore.last.stackTrace, equals(stack));

      expect(_exceptionsStore, isNotEmpty);
      expect(_logsStore, isEmpty);
      expect(_errorsStore, isEmpty);
    });

    test('logCustom with a TalkerError routes to onError', () {
      final error = ArgumentError('bad argument');
      talker.logCustom(TalkerError(error, message: 'custom'));

      expect(_errorsStore.last.error, equals(error));
      expect(_errorsStore.last.message, equals('custom'));

      expect(_errorsStore, isNotEmpty);
      expect(_logsStore, isEmpty);
      expect(_exceptionsStore, isEmpty);
    });

    test('logCustom still routes a plain TalkerLog to onLog', () {
      talker.logCustom(TalkerLog('custom'));

      expect(_logsStore.last.message, equals('custom'));

      expect(_logsStore, isNotEmpty);
      expect(_errorsStore, isEmpty);
      expect(_exceptionsStore, isEmpty);
    });

    test('error with an Error keeps the TalkerLog in history and stream',
        () async {
      final error = ArgumentError('bad argument');
      talker.error('log', error);

      expect(talker.history.single, isA<TalkerLog>());
      expect(talker.history.single.message, equals('log'));
      expect(_errorsStore.last.error.toString(), equals(error.toString()));
      final streamedFuture = talker.stream.first;
      talker.error('second', error);
      final streamed = await streamedFuture;
      expect(streamed, isA<TalkerLog>());
      expect(streamed.message, equals('second'));
    });

    test('info with an Exception still routes to onLog', () {
      final exception = Exception('boom');
      talker.info('log', exception);

      expect(_logsStore.last.exception, equals(exception));
      expect(_logsStore, isNotEmpty);
      expect(_errorsStore, isEmpty);
      expect(_exceptionsStore, isEmpty);
    });

    test('logCustom routes an error-level TalkerLog to onError', () {
      talker.logCustom(
        TalkerLog(
          'custom',
          logLevel: LogLevel.error,
        ),
      );

      expect(_errorsStore.last.generateTextMessage(), contains('custom'));
      expect(_errorsStore, isNotEmpty);
      expect(_logsStore, isEmpty);
      expect(_exceptionsStore, isEmpty);
    });

    test('error-level log wrapper does not duplicate its message', () {
      talker.error('unique error message');

      expect(_errorsStore.last.generateTextMessage(),
          contains('unique error message'));
      expect(
        'unique error message'.allMatches(
          _errorsStore.last.generateTextMessage(),
        ),
        hasLength(1),
      );
    });

    test('observer-triggered logs keep causal order', () {
      final observer = _ReentrantObserver();
      final reentrantTalker = Talker(observer: observer);
      observer.talker = reentrantTalker;
      reentrantTalker.error('outer');
      reentrantTalker.info('after');

      expect(
        reentrantTalker.history.map((data) => data.message),
        equals(['outer', 'inner', 'after']),
      );
    });

    test(
        'custom log level method logs correct message, exception, and stack trace',
        () {
      final exception = "Test exception";
      final stack = StackTrace.fromString("Test stack");
      final logMessage = 'log';
      talker.log(logMessage,
          logLevel: LogLevel.debug, exception: exception, stackTrace: stack);

      expect(_logsStore.last.message, equals(logMessage));
      expect(_logsStore.last.exception.toString(), equals(exception));
      expect(_logsStore.last.stackTrace, equals(stack));

      expect(_logsStore, isNotEmpty);
      expect(_errorsStore, isEmpty);
      expect(_exceptionsStore, isEmpty);
    });
  });
}
