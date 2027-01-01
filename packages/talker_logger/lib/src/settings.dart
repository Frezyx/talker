import 'package:talker_logger/talker_logger.dart';

final _defaultColors = {
  LogLevel.critical: AnsiPen()..red(),
  LogLevel.error: AnsiPen()..red(),
  LogLevel.warning: AnsiPen()..yellow(),
  LogLevel.verbose: AnsiPen()..gray(),
  LogLevel.info: AnsiPen()..blue(),
  LogLevel.debug: AnsiPen()..gray(),
};

/// Logger customization settings
class TalkerLoggerSettings {
  TalkerLoggerSettings({
    Map<LogLevel, AnsiPen>? colors,
    this.enable = true,
    this.defaultTitle = 'LOG',
    this.level = LogLevel.verbose,
    this.lineSymbol = '─',
    this.maxLineWidth = 110,
    this.enableColors = true,
    this.maxMessageLength,
  }) : assert(
          maxMessageLength == null || maxMessageLength >= 0,
          'maxMessageLength must be null or >= 0',
        ) {
    if (colors != null) {
      this.colors.addAll(colors);
    }
  }

  /// Field to setup custom log colors
  ///```dart
  /// final logger = TalkerLogger(
  ///   settings: TalkerLoggerSettings(
  ///     colors: {
  ///       LogLevel.critical: AnsiPen()..red(),
  ///       LogLevel.error: AnsiPen()..magenta(),
  ///       LogLevel.info: AnsiPen()..cyan(),
  ///     },
  ///     enableColors: true,
  ///   ),
  /// );
  /// ```
  final Map<LogLevel, AnsiPen> colors = {..._defaultColors};

  ///  Field for enable and disable print logger
  bool enable;

  /// Title of default log without [LogLevel]
  final String defaultTitle;

  /// Current log level
  /// All messages with a priority below this will be ignored
  final LogLevel level;

  ///The symbol separating logs by lower border
  final String lineSymbol;

  /// Maximum width of the lower border
  final int maxLineWidth;

  /// Field for enable and disable colored logs
  final bool enableColors;

  /// Maximum length of a [String] log message before it is truncated.
  ///
  /// When set and a message is longer than this value, only the first
  /// `maxMessageLength` characters are formatted and printed, followed by
  /// a marker with the number of removed characters. This avoids spending
  /// time formatting and printing very large messages.
  ///
  /// When `null` (the default), messages are never truncated.
  /// Non-[String] messages are not truncated.
  final int? maxMessageLength;

  TalkerLoggerSettings copyWith({
    Map<LogLevel, AnsiPen>? colors,
    String? defaultTitle,
    LogLevel? level,
    String? lineSymbol,
    int? maxLineWidth,
    bool? enableColors,
    int? maxMessageLength,
  }) {
    return TalkerLoggerSettings(
      colors: {...this.colors, ...?colors},
      defaultTitle: defaultTitle ?? this.defaultTitle,
      level: level ?? this.level,
      lineSymbol: lineSymbol ?? this.lineSymbol,
      maxLineWidth: maxLineWidth ?? this.maxLineWidth,
      enableColors: enableColors ?? this.enableColors,
      maxMessageLength: maxMessageLength ?? this.maxMessageLength,
    );
  }
}
