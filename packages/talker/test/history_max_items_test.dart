import 'package:talker/talker.dart';
import 'package:test/test.dart';

void main() {
  group('DefaultTalkerHistory maxHistoryItems', () {
    TalkerLog log(String m) => TalkerLog(m);

    test('maxHistoryItems = 0 does not throw and stores nothing', () {
      final history = DefaultTalkerHistory(
        TalkerSettings(maxHistoryItems: 0, useConsoleLogs: false),
      );
      expect(() => history.write(log('a')), returnsNormally);
      expect(history.history, isEmpty);
    });

    test('drops oldest items when limit is reached', () {
      final history = DefaultTalkerHistory(
        TalkerSettings(maxHistoryItems: 2, useConsoleLogs: false),
      );
      for (final m in ['a', 'b', 'c']) {
        history.write(log(m));
      }
      expect(history.history.map((e) => e.message), ['b', 'c']);
    });

    test('shrinks to the limit when pre-seeded history exceeds it', () {
      final history = DefaultTalkerHistory(
        TalkerSettings(maxHistoryItems: 2, useConsoleLogs: false),
        history: [log('a'), log('b'), log('c')],
      );
      history.write(log('d'));
      expect(
          history.history.map((e) => e.message), ['d', 'c'].reversed.toList());
    });

    test('trims seeded history to the limit on construction', () {
      final history = DefaultTalkerHistory(
        TalkerSettings(maxHistoryItems: 2, useConsoleLogs: false),
        history: [log('a'), log('b'), log('c')],
      );
      expect(history.history.map((e) => e.message), ['b', 'c']);
    });

    test('drops seeded history when limit is 0', () {
      final history = DefaultTalkerHistory(
        TalkerSettings(maxHistoryItems: 0, useConsoleLogs: false),
        history: [log('a'), log('b')],
      );
      expect(history.history, isEmpty);
    });

    test('configure with a lower limit trims existing history', () {
      final talker = Talker(
        settings: TalkerSettings(maxHistoryItems: 5, useConsoleLogs: false),
      );
      for (final m in ['a', 'b', 'c', 'd']) {
        talker.info(m);
      }
      talker.configure(
        settings: TalkerSettings(maxHistoryItems: 2, useConsoleLogs: false),
      );
      expect(talker.history.map((e) => e.message), ['c', 'd']);
    });
  });
}
