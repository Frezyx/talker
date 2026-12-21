import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:talker_flutter/src/controller/controller.dart';
import 'package:talker_flutter/src/ui/talker_monitor/talker_monitor.dart';
import 'package:talker_flutter/src/ui/widgets/log_filters.dart';
import 'package:talker_flutter/src/ui/widgets/talker_view_appbar.dart';
import 'package:talker_flutter/talker_flutter.dart';

import 'talker_actions/talker_actions.dart';

class TalkerView extends StatefulWidget {
  const TalkerView({
    Key? key,
    required this.talker,
    this.controller,
    this.scrollController,
    this.theme = const TalkerScreenTheme(),
    this.appBarTitle,
    this.itemsBuilder,
    this.appBarLeading,
    this.customSettings = const [],
    this.isLogsExpanded = true,
    this.isLogOrderReversed = true,
  }) : super(key: key);

  /// Talker implementation
  final Talker talker;

  /// Theme for customize [TalkerScreen]
  final TalkerScreenTheme theme;

  /// Screen [AppBar] title
  final String? appBarTitle;

  /// Screen [AppBar] leading
  final Widget? appBarLeading;

  /// Optional Builder to customize
  /// log items cards in list
  final TalkerDataBuilder? itemsBuilder;

  final TalkerViewController? controller;

  final ScrollController? scrollController;

  /// Optional custom settings
  final List<CustomSettingsGroup> customSettings;

  /// {@template talker_flutter_is_log_exapanded}
  /// If true, all logs will be initially expanded
  /// {@endtemplate}
  final bool isLogsExpanded;

  /// {@template talker_flutter_is_log_order_reversed}
  /// if true, latest logs will be on the top of the list
  /// {@endtemplate}
  final bool isLogOrderReversed;

  @override
  State<TalkerView> createState() => _TalkerViewState();
}

class _TalkerViewState extends State<TalkerView> {
  final _internalScroll = ScrollController();
  ScrollController get _scroll => widget.scrollController ?? _internalScroll;
  List<TalkerData> _shown = const [];
  bool? _previousOrder;

  @override
  void didUpdateWidget(TalkerView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.talker != oldWidget.talker) _shown = const [];
  }

  @override
  void dispose() {
    _internalScroll.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  late final _controller =
      widget.controller ??
      TalkerViewController(
        talker: widget.talker,
        expandedLogs: widget.isLogsExpanded,
        isLogOrderReversed: widget.isLogOrderReversed,
      );

  @override
  Widget build(BuildContext context) {
    final talkerTheme = widget.theme;
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Column(
        children: [
          TalkerViewAppBar(
            title: widget.appBarTitle,
            leading: widget.appBarLeading,
            talker: widget.talker,
            talkerTheme: talkerTheme,
            onMonitorTap: () => _openTalkerMonitor(context),
            onActionsTap: () => _openActions(context),
            onSettingsTap: () => _openSettings(context, talkerTheme),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              bottom: false,
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, child) =>
                    TalkerBuilder(talker: widget.talker, builder: _buildLogs),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool get _atLatest =>
      !_scroll.hasClients ||
      (_controller.isLogOrderReversed
              ? _scroll.position.extentBefore
              : _scroll.position.extentAfter) <
          1;

  void _jumpToLatest([int retries = 2]) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients || _atLatest) return;
      // A lazy list estimates its bottom until the last row is laid out.
      _scroll.jumpTo(
        _controller.isLogOrderReversed ? 0 : _scroll.position.maxScrollExtent,
      );
      if (retries > 0) _jumpToLatest(retries - 1);
    });
  }

  Widget _buildLogs(BuildContext context, List<TalkerData> history) {
    final newestFirst = _controller.isLogOrderReversed;
    final sameOrder = _previousOrder == newestFirst;
    _previousOrder = newestFirst;
    // Talker mutates its bounded history in place, even when its length stays constant.
    final changed = !identical(_shown.lastOrNull, history.lastOrNull);
    final paused =
        changed &&
        sameOrder &&
        _shown.isNotEmpty &&
        history.isNotEmpty &&
        !_atLatest;
    if (!paused && (changed || _shown.length != history.length)) {
      if (!newestFirst && sameOrder && _shown.isNotEmpty && _atLatest) {
        _jumpToLatest();
      }
      _shown = List.of(history);
    }
    final list = _logList(_shown);
    final pending = paused
        ? history
              .skip(
                history.lastIndexWhere((e) => identical(e, _shown.last)) + 1,
              )
              .where(_controller.matches)
              .length
        : 0;
    void resume() {
      _controller.focusedResult = null;
      setState(() => _shown = const []);
      _jumpToLatest();
    }

    return Stack(
      children: [
        NotificationListener<ScrollEndNotification>(
          onNotification: (event) {
            if (paused && event.depth == 0 && _atLatest) resume();
            return false;
          },
          child: list,
        ),
        if (pending > 0)
          Positioned(
            top: newestFirst ? 8 : null,
            bottom: newestFirst
                ? null
                : MediaQuery.paddingOf(context).bottom + 8,
            left: 0,
            right: 0,
            child: Center(
              child: FilledButton.icon(
                onPressed: resume,
                icon: Icon(
                  newestFirst ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 16,
                ),
                label: Text(pending == 1 ? '1 new log' : '$pending new logs'),
              ),
            ),
          ),
      ],
    );
  }

  Widget _logList(List<TalkerData> data) {
    final talkerTheme = widget.theme;
    final rows = _rows(data);
    final focus = _controller.focusedResult;
    final index = focus == null
        ? -1
        : rows.indexWhere((row) => identical(row.$1, focus));
    final counts = <String, int>{};
    for (final item in data) {
      final key = item.key;
      if (key != null) counts[key] = (counts[key] ?? 0) + 1;
    }
    for (final key in [
      ..._controller.filter.enabledKeys,
      ..._controller.filter.disabledKeys,
    ]) {
      counts.putIfAbsent(key, () => 0);
    }

    return CustomScrollView(
      controller: _scroll,
      physics: const BouncingScrollPhysics(),
      slivers: [
        SliverFloatingHeader(
          child: LogFilters(
            controller: _controller,
            theme: talkerTheme,
            settings: widget.talker.settings,
            counts: counts,
            total: data.length,
            resultCount: rows.length,
            resultIndex: index,
            onResult: (i) {
              _scroll.jumpTo(0);
              _controller.focusedResult = i < 0 ? null : rows[i].$1;
              _controller.update();
            },
          ),
        ),
        if (rows.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.article_outlined,
                      size: 40,
                      color: talkerTheme.textColor.withValues(alpha: 0.75),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      data.isEmpty ? 'No logs yet' : 'No matching logs',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: talkerTheme.textColor,
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (data.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Try another search or filter.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: talkerTheme.textColor.withValues(alpha: 0.78),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          )
        else
          SliverList(
            delegate: SliverChildBuilderDelegate((context, i) {
              final row = index < 0 ? i : index;
              final (data, count) = rows[row];
              if (widget.itemsBuilder != null) {
                return widget.itemsBuilder!.call(context, data);
              }
              final older = row + (_controller.isLogOrderReversed ? 1 : -1);
              return TalkerDataCard(
                data: data,
                interval:
                    _controller.showIntervals &&
                        older >= 0 &&
                        older < rows.length
                    ? data.time.difference(rows[older].$1.time)
                    : null,
                repeatCount: count,
                density: _controller.density,
                backgroundColor: widget.theme.cardColor,
                textColor: widget.theme.textColor,
                searchQuery: _controller.filter.searchQuery,
                onCopyTap: () => _copyTalkerDataItemText(data),
                matchCase: _controller.matchCase,
                expanded: index >= 0 || _controller.expandedLogs,
                color: data.getFlutterColor(widget.theme),
              );
            }, childCount: index < 0 ? rows.length : 1),
          ),
        SliverToBoxAdapter(
          child: SizedBox(height: 8 + MediaQuery.paddingOf(context).bottom),
        ),
      ],
    );
  }

  List<TalkerData> _getFilteredLogs(List<TalkerData> data) =>
      data.where(_controller.matches).toList();

  List<(TalkerData, int)> _rows(List<TalkerData> history) {
    final rows = <(TalkerData, int)>[];
    final ordered = _controller.isLogOrderReversed ? history.reversed : history;
    TalkerData? previous;
    for (final item in ordered) {
      if (!_controller.matches(item)) {
        previous = null;
        continue;
      }
      if (widget.itemsBuilder == null &&
          previous != null &&
          _sameLog(previous, item)) {
        final (first, count) = rows.last;
        rows.last = (first, count + 1);
      } else {
        rows.add((item, 1));
      }
      previous = item;
    }
    return rows;
  }

  // The same URL can represent requests with entirely different payloads.
  bool _sameLog(TalkerData a, TalkerData b) =>
      a.key != TalkerKey.httpRequest &&
      a.key != TalkerKey.httpResponse &&
      a.key != TalkerKey.httpError &&
      a.runtimeType == b.runtimeType &&
      a.key == b.key &&
      a.title == b.title &&
      a.logLevel == b.logLevel &&
      a.message == b.message &&
      a.exception == b.exception &&
      a.error == b.error &&
      a.stackTrace == b.stackTrace;

  void _openSettings(BuildContext context, TalkerScreenTheme theme) {
    final talker = ValueNotifier(widget.talker);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return TalkerSettingsBottomSheet(
          controller: _controller,
          talkerScreenTheme: theme,
          talker: talker,
          customSettings: widget.customSettings,
        );
      },
    );
  }

  void _openTalkerMonitor(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            TalkerMonitor(theme: widget.theme, talker: widget.talker),
      ),
    );
  }

  void _copyTalkerDataItemText(TalkerData data) {
    final text = data.generateTextMessage(
      timeFormat: widget.talker.settings.timeFormat,
    );
    Clipboard.setData(ClipboardData(text: text));
    _showSnackBar(context, 'Log item is copied in clipboard');
  }

  void _showSnackBar(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _openActions(BuildContext context) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return TalkerActionsBottomSheet(
          actions: [
            TalkerActionItem(
              onTap: _controller.toggleLogOrder,
              title: 'Reverse logs',
              icon: Icons.swap_vert,
            ),
            TalkerActionItem(
              onTap: () => _copyAllLogs(context),
              title: 'Copy all logs',
              icon: Icons.copy,
            ),
            TalkerActionItem(
              onTap: () => _copyFilteredLogs(context),
              title: 'Copy filtered logs',
              icon: Icons.copy,
            ),
            TalkerActionItem(
              onTap: _toggleLogsExpanded,
              title: _controller.expandedLogs ? 'Collapse logs' : 'Expand logs',
              icon: _controller.expandedLogs
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
            ),
            TalkerActionItem(
              onTap: _cleanHistory,
              title: 'Clean history',
              icon: Icons.delete_outline,
            ),
            TalkerActionItem(
              onTap: _shareLogsInFile,
              title: 'Share logs file',
              icon: Icons.ios_share_outlined,
            ),
          ],
          talkerScreenTheme: widget.theme,
        );
      },
    );
  }

  Future<void> _shareLogsInFile() async {
    await _controller.downloadLogsFile(
      widget.talker.history.text(timeFormat: widget.talker.settings.timeFormat),
    );
  }

  void _cleanHistory() {
    widget.talker.cleanHistory();
    _controller.update();
  }

  void _toggleLogsExpanded() {
    _controller.toggleExpandedLogs();
  }

  void _copyAllLogs(BuildContext context) {
    Clipboard.setData(
      ClipboardData(
        text: widget.talker.history.text(
          timeFormat: widget.talker.settings.timeFormat,
        ),
      ),
    );
    _showSnackBar(context, 'All logs copied in buffer');
  }

  void _copyFilteredLogs(BuildContext context) {
    Clipboard.setData(
      ClipboardData(
        text: _getFilteredLogs(widget.talker.history)
            .text(timeFormat: widget.talker.settings.timeFormat),
      ),
    );
    _showSnackBar(context, 'All filtered logs copied in buffer');
  }
}
