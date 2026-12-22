import 'package:talker/talker.dart';

/// Base implementation of [TalkerHistory]
/// to save the history locally
class DefaultTalkerHistory implements TalkerHistory {
  /// Take [TalkerSettings] as required parameter
  DefaultTalkerHistory(this.settings, {List<TalkerData>? history}) {
    if (history != null) {
      // Keep only the newest entries allowed by the limit, so a seeded history
      // (or one carried over by Talker.configure) never exceeds it.
      final max = settings.maxHistoryItems;
      if (max > 0) {
        _history.addAll(
          history.length > max
              ? history.sublist(history.length - max)
              : history,
        );
      }
    }
  }

  /// Bring [TalkerSettings] to manage some configuration.
  final TalkerSettings settings;

  /// Save locally
  final _history = <TalkerData>[];

  /// Return list of history
  @override
  List<TalkerData> get history => _history;

  @override
  void clean() {
    /// Check if you can clear the history.
    if (settings.useHistory) {
      _history.clear();
    }
  }

  @override
  void write(TalkerData data) {
    /// Check if you are authorized to write.
    if (settings.useHistory && settings.enabled) {
      /// Check if you have reached the max number of history and delete them.
      // Keep room for the new item. A non-positive limit stores nothing
      // instead of throwing a RangeError from removing on an empty list.
      final max = settings.maxHistoryItems;
      if (max <= 0) {
        _history.clear();
        return;
      }
      if (_history.length >= max) {
        _history.removeRange(0, _history.length - max + 1);
      }
      _history.add(data);
    }
  }
}

/// Base class for create your own implementation of history
///
/// The history stores all information about all events like
/// occurred errors [TalkerError]s, exceptions [TalkerException]s
/// and logs [TalkerLog]s that have been sent
abstract class TalkerHistory {
  /// Return List of [TalkerDataInterface]
  List<TalkerData> get history;

  /// Called when [Talker] handle [cleanHistory].
  /// For example, [TalkerView] handle the [Talker.cleanHistory]
  void clean();

  /// Called when [Talker] handle an [TalkerDataInterface] log
  void write(TalkerData data);
}
