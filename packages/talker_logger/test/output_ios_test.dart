import 'dart:async';

import 'package:talker_logger/src/logger_io.dart';
import 'package:talker_logger/talker_logger.dart';
import 'package:test/test.dart';

String _blue(String text) => '\x1B[38;5;4m$text\x1B[0m';

void main() {
  test('removeColorCodes keeps everything except color codes', () {
    expect(
      removeColorCodes(
          '${_blue('[0m] a')}\n\n\x1B[1;48;5;2m${'b' * 600}\x1B[0m'),
      '[0m] a\n\n${'b' * 600}',
    );
  });

  test('default output is unchanged on other platforms', () {
    final output = <String>[];
    runZoned(
      () {
        TalkerLogger().info('${'x' * 600}\n\ny');
        TalkerLogger(
          formatter: const ColoredLoggerFormatter(),
          settings: TalkerLoggerSettings(enableColors: false),
        ).info('a\n\nb');
      },
      zoneSpecification: ZoneSpecification(
        print: (_, __, ___, line) => output.add(line),
      ),
    );
    expect(output, [
      _blue('┌${'─' * 110}'),
      _blue('│ ${'x' * 600}'),
      _blue('│ '),
      _blue('│ y'),
      _blue('└${'─' * 110}'),
      'a',
      '',
      'b',
      '─' * 110,
    ]);
  }, testOn: 'vm');
}
