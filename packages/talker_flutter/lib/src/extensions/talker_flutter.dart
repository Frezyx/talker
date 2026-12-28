import 'dart:async';
import 'dart:developer' show log;

import 'package:flutter/foundation.dart';
import 'package:talker_flutter/talker_flutter.dart';

extension TalkerFlutter on Talker {
  static Talker init({
    TalkerLogger? logger,
    TalkerObserver? observer,
    TalkerSettings? settings,
    TalkerFilter? filter,
  }) => Talker(
    logger: logger ?? TalkerLogger(output: _defaultFlutterOutput),
    observer: observer,
    settings: settings,
    filter: filter,
  );

  /// Default output function for Flutter:
  /// - On web, prints to console.
  /// - On iOS, uses `dart:developer.log`.
  /// - On macOS, prints to console, except in release mode.
  /// - On other platforms, uses `debugPrint`.
  static void _defaultFlutterOutput(String message) {
    if (kIsWeb) {
      // ignore: avoid_print
      print(message);
      return;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        log(message, name: 'Talker');
        break;
      case TargetPlatform.macOS:
        // The root zone avoids a loop when the app sends its prints to Talker.
        if (!kReleaseMode) message.split('\n').forEach(Zone.root.print);
        break;
      default:
        debugPrint(message);
    }
  }
}
