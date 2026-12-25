import 'package:talker_logger/talker_logger.dart';
import 'package:test/test.dart';

void main() {
  group('TalkerLoggerSettings', () {
    test('constructor sets correct values', () {
      final settings = TalkerLoggerSettings(
        colors: {LogLevel.error: AnsiPen()..red()},
        defaultTitle: 'CUSTOM_TITLE',
        level: LogLevel.error,
        lineSymbol: '*',
        maxLineWidth: 120,
        enableColors: false,
      );

      expect(settings.colors.length, equals(6));
      expect(settings.defaultTitle, equals('CUSTOM_TITLE'));
      expect(settings.level, equals(LogLevel.error));
      expect(settings.lineSymbol, equals('*'));
      expect(settings.maxLineWidth, equals(120));
      expect(settings.enableColors, isFalse);
    });

    test('copyWith returns a new instance with updated values', () {
      final originalSettings = TalkerLoggerSettings(
        colors: {LogLevel.error: AnsiPen()..red()},
        defaultTitle: 'CUSTOM_TITLE',
        level: LogLevel.error,
        lineSymbol: '*',
        maxLineWidth: 120,
        enableColors: false,
      );

      final updatedSettings = originalSettings.copyWith(
        colors: {LogLevel.debug: AnsiPen()..green()},
        defaultTitle: 'NEW_TITLE',
        level: LogLevel.debug,
        lineSymbol: '-',
        maxLineWidth: 80,
        enableColors: true,
      );

      expect(
        updatedSettings.colors.length,
        equals(6),
      );
      expect(updatedSettings.colors[LogLevel.debug], isNotNull);
      expect(updatedSettings.defaultTitle, equals('NEW_TITLE'));
      expect(updatedSettings.level, equals(LogLevel.debug));
      expect(updatedSettings.lineSymbol, equals('-'));
      expect(updatedSettings.maxLineWidth, equals(80));
      expect(updatedSettings.enableColors, isTrue);
    });

    test('custom colors stay within their own settings', () {
      final before = TalkerLoggerSettings();
      final custom = TalkerLoggerSettings(
        colors: {LogLevel.info: AnsiPen()..xterm(200)},
      );
      final after = TalkerLoggerSettings();
      final defaultColor = (AnsiPen()..blue()).fcolor;

      expect(before.colors[LogLevel.info]?.fcolor, defaultColor);
      expect(custom.colors[LogLevel.info]?.fcolor, 200);
      expect(after.colors[LogLevel.info]?.fcolor, defaultColor);
    });

    test('copyWith keeps custom colors it does not replace', () {
      final keptPen = AnsiPen()..xterm(200);
      final newPen = AnsiPen()..xterm(201);
      final copy = TalkerLoggerSettings(colors: {LogLevel.error: keptPen})
          .copyWith(colors: {LogLevel.debug: newPen});

      expect(copy.colors[LogLevel.error], keptPen);
      expect(copy.colors[LogLevel.debug], newPen);
    });
  });
}
