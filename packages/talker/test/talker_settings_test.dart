import 'package:talker/talker.dart';
import 'package:test/test.dart';

import '../example/talker_example.dart';

void main() {
  final talker = Talker();
  group('TalkerSettings', () {
    setUp(() {
      talker.cleanHistory();
    });

    test('Register errors', () async {
      final settings = TalkerSettings(
        useConsoleLogs: false,
      );
      talker.configure(
        settings: settings,
        logger: TalkerLogger(),
      );
      final httpLog = HttpTalkerLog('Http good');
      talker.logCustom(httpLog);

      expect(
        talker.history.whereType<HttpTalkerLog>().isNotEmpty,
        true,
      );
    });

    test('copyWith', () async {
      final settings = TalkerSettings();
      final newSettings = settings.copyWith(
        enabled: false,
        useHistory: false,
        useConsoleLogs: false,
        maxHistoryItems: 999,
      );

      expect(newSettings.enabled, false);
      expect(newSettings.useConsoleLogs, false);
      expect(newSettings.useHistory, false);
      expect(newSettings.maxHistoryItems, 999);
    });

    test('copyWith empty', () async {
      final settings = TalkerSettings();
      final newSettings = settings.copyWith();

      expect(newSettings.enabled, true);
      expect(newSettings.useConsoleLogs, true);
      expect(newSettings.useHistory, true);
      expect(newSettings.maxHistoryItems, 1000);
    });

    test('Custom log: verifies custom pen is applied to settings', () async {
      final pen = AnsiPen()..green();

      final settings = TalkerSettings(
        useConsoleLogs: false,
        colors: {
          YourCustomKey.logKey: pen,
        },
      );

      final talker = Talker(settings: settings);

      final customLog = YourCustomKey('Custom log message');
      talker.logCustom(customLog);

      expect(
        settings.colors[YourCustomKey.logKey],
        pen,
      );
    });

    test('Custom log: verifies custom title is applied to settings', () async {
      final settings = TalkerSettings(
        useConsoleLogs: false,
        titles: {
          YourCustomKey.logKey: 'Custom title',
        },
      );

      final talker = Talker(settings: settings);

      final customLog = YourCustomKey('Custom log message');
      talker.logCustom(customLog);

      expect(
        settings.titles[YourCustomKey.logKey],
        'Custom title',
      );
    });

    test('custom titles and colors stay within their own Talker', () {
      final before = Talker();
      final custom = Talker(
        settings: TalkerSettings(
          titles: {TalkerKey.info: 'Information'},
          colors: {TalkerKey.info: AnsiPen()..xterm(200)},
        ),
      );
      final after = Talker();

      String title(Talker t) => t.settings.getTitleByKey(TalkerKey.info);
      String colored(Talker t) => t.settings.getPenByKey(TalkerKey.info)('x');
      final customColored = (AnsiPen()..xterm(200))('x');
      final defaultColored = (AnsiPen()..blue())('x');

      expect([before, custom, after].map(title), [
        'info',
        'Information',
        'info',
      ]);
      expect([before, custom, after].map(colored), [
        defaultColored,
        customColored,
        defaultColored,
      ]);
    });

    test('handle prints exceptions in the color of its own Talker', () {
      final output = <String>[];
      Talker create([TalkerSettings? settings]) => Talker(
            settings: settings,
            logger: TalkerLogger(output: output.add),
          );

      final before = create();
      final custom = create(
        TalkerSettings(colors: {TalkerKey.error: AnsiPen()..xterm(200)}),
      );
      final after = create();
      for (final talker in [before, custom, after]) {
        talker.handle(Exception('test'));
      }

      expect(output, [
        contains('38;5;1m'),
        contains('38;5;200m'),
        contains('38;5;1m'),
      ]);
    });

    test('editing titles and colors does not affect other settings', () {
      final edited = TalkerSettings();
      final other = TalkerSettings();
      edited.titles['edited-key'] = 'Edited';
      edited.colors['edited-key'] = AnsiPen()..xterm(200);

      expect(edited.getTitleByKey('edited-key'), 'Edited');
      expect(other.titles, isNot(contains('edited-key')));
      expect(other.colors, isNot(contains('edited-key')));
      expect(TalkerSettings().titles, isNot(contains('edited-key')));
    });

    test('copyWith keeps custom titles and colors it does not replace', () {
      final keptPen = AnsiPen()..xterm(200);
      final newPen = AnsiPen()..xterm(201);
      final settings = TalkerSettings(
        titles: {'kept-key': 'Kept'},
        colors: {'kept-key': keptPen},
      );
      final copy = settings.copyWith(
        titles: {TalkerKey.route: 'New'},
        colors: {TalkerKey.route: newPen},
      );

      expect(copy.titles['kept-key'], 'Kept');
      expect(copy.colors['kept-key'], keptPen);
      expect(copy.titles[TalkerKey.route], 'New');
      expect(copy.colors[TalkerKey.route], newPen);
      expect(settings.copyWith().titles['kept-key'], 'Kept');
      expect(settings.copyWith().colors['kept-key'], keptPen);
    });

    test('copyWith does not change the original settings', () {
      final settings = TalkerSettings();
      final pen = AnsiPen()..xterm(200);
      settings.copyWith(
        titles: {TalkerKey.blocEvent: 'New'},
        colors: {TalkerKey.blocEvent: pen},
      );

      expect(settings.titles[TalkerKey.blocEvent], 'bloc-event');
      expect(settings.colors[TalkerKey.blocEvent], isNot(pen));
    });

    test('registerKeys adds unique keys to its own settings only', () {
      final settings = TalkerSettings();
      settings.registerKeys(['a', 'b']);
      settings.registerKeys(['b', 'c']);

      expect(settings.registeredKeys, ['a', 'b', 'c']);
      expect(TalkerSettings().registeredKeys, isEmpty);
    });
  });
}

class HttpTalkerLog extends TalkerLog {
  HttpTalkerLog(String message) : super(message);

  @override
  AnsiPen get pen => AnsiPen()..blue();

  @override
  String generateTextMessage(
      {TimeFormat timeFormat = TimeFormat.timeAndSeconds}) {
    return pen.write(message ?? '');
  }
}
