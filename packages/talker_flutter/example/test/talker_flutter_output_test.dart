@TestOn('vm')
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:talker_flutter/talker_flutter.dart';

void main() {
  void usePlatform(TargetPlatform platform, DebugPrintCallback callback) {
    final original = debugPrint;
    debugDefaultTargetPlatformOverride = platform;
    debugPrint = callback;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      debugPrint = original;
    });
  }

  for (final platform in [
    TargetPlatform.android,
    TargetPlatform.fuchsia,
    TargetPlatform.linux,
    TargetPlatform.windows,
  ]) {
    test('init() on $platform uses debugPrint with colors', () {
      final output = <String?>[];
      usePlatform(platform, (message, {wrapWidth}) => output.add(message));

      TalkerFlutter.init().info('message');

      expect(output.single, startsWith('\x1B[38;5;4m┌'));
      expect(output.single, contains('message\x1B[0m\n'));
    });
  }

  for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
    test('init() on $platform does not log its own output again', () {
      final talker = TalkerFlutter.init();
      var calls = 0;
      void sendToTalker(String? message) {
        if (++calls > 5) fail('Talker logs its own output in a loop');
        talker.debug(message);
      }

      usePlatform(platform, (message, {wrapWidth}) => sendToTalker(message));

      runZoned(
        () {
          debugPrint('from debugPrint');
          // ignore: avoid_print
          print('from print');
        },
        zoneSpecification: ZoneSpecification(
          print: (_, __, ___, line) => sendToTalker(line),
        ),
      );

      expect(
        talker.history.map((log) => log.message),
        ['from debugPrint', 'from print'],
      );
    });
  }
}
