import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/src/utils/download_logs/donwload_logs.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// Controller to work with [TalkerScreen]
class TalkerViewController extends ChangeNotifier {
  TalkerViewController({
    required Talker talker,
    bool expandedLogs = true,
    isLogOrderReversed = true,
  }) : _expandedLogs = expandedLogs, // ignore: prefer_initializing_formals
       _isLogOrderReversed = isLogOrderReversed;

  /// Filter for selecting specific logs and errors on [TalkerScreen] and [TalkerView]
  /// by their keys [TalkerData.key] and by string query [TalkerFilter.searchQuery]
  /// Works only on screen (don't affect [Talker.filter])
  // Talker 5.4.2 still has a non-const constructor.
  // ignore: prefer_const_constructors
  TalkerFilter _uiFilter = TalkerFilter();

  bool _matchCase = false;
  bool get matchCase => _matchCase;
  TalkerData? focusedResult;

  void toggleMatchCase() {
    _matchCase = !_matchCase;
    focusedResult = null;
    notifyListeners();
  }

  bool matches(TalkerData item) =>
      filter.filter(item) &&
      (!matchCase ||
          (filter.searchQuery ?? '').isEmpty ||
          item.generateTextMessage().contains(filter.searchQuery!));

  TalkerLogDensity _density = TalkerLogDensity.comfortable;
  TalkerLogDensity get density => _density;
  set density(TalkerLogDensity value) {
    _density = value;
    _expandedLogs = value != TalkerLogDensity.compact;
    notifyListeners();
  }

  bool _expandedLogs;
  bool _isLogOrderReversed;
  bool _showIntervals = false;
  bool get showIntervals => _showIntervals;
  set showIntervals(bool value) {
    _showIntervals = value;
    notifyListeners();
  }

  /// Filter for selecting specific logs and errors
  TalkerFilter get filter => _uiFilter;
  set filter(TalkerFilter val) {
    focusedResult = null;
    _uiFilter = val;
    notifyListeners();
  }

  bool get expandedLogs => _expandedLogs;

  void toggleExpandedLogs() {
    _expandedLogs = !_expandedLogs;
    notifyListeners();
  }

  bool get isLogOrderReversed => _isLogOrderReversed;

  /// Toggle log order (earliest or latest first)
  void toggleLogOrder() {
    _isLogOrderReversed = !_isLogOrderReversed;
    notifyListeners();
  }

  /// Method for updating a search query based on errors and logs
  void updateFilterSearchQuery(String query) {
    filter = filter.copyWith(searchQuery: query);
  }

  void addFilterKey(String key) {
    filter = filter.copyWith(
      enabledKeys: [...filter.enabledKeys, key],
      disabledKeys: [...filter.disabledKeys]..remove(key),
    );
  }

  void removeFilterKey(String key) {
    filter = filter.copyWith(enabledKeys: [...filter.enabledKeys]..remove(key));
  }

  void toggleExcludedKey(String key) {
    final disabled = [...filter.disabledKeys];
    if (!disabled.remove(key)) disabled.add(key);
    filter = filter.copyWith(
      enabledKeys: [...filter.enabledKeys]..remove(key),
      disabledKeys: disabled,
    );
  }

  Future<void> downloadLogsFile(String logs) async => await downloadFile(logs);

  /// Redefinition [notifyListeners]
  void update() => notifyListeners();
}
