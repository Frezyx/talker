import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/src/controller/controller.dart';
import 'package:talker_flutter/talker_flutter.dart';

class LogFilters extends StatefulWidget {
  const LogFilters({
    super.key,
    required this.controller,
    required this.theme,
    required this.settings,
    required this.counts,
    required this.total,
  });

  final TalkerViewController controller;
  final TalkerScreenTheme theme;
  final TalkerSettings settings;
  final Map<String, int> counts;
  final int total;

  @override
  State<LogFilters> createState() => _LogFiltersState();
}

class _LogFiltersState extends State<LogFilters> {
  late final _search = TextEditingController(
    text: widget.controller.filter.searchQuery,
  );
  bool _expanded = false;
  bool _overflows = false;
  static const _toggleWidth = 36.0;
  static const _fadeWidth = 22.0;

  @override
  void didUpdateWidget(LogFilters oldWidget) {
    super.didUpdateWidget(oldWidget);
    final query = widget.controller.filter.searchQuery ?? '';
    if (_search.text != query) _search.text = query;
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.theme;
    final controller = widget.controller;
    final selected = controller.filter.enabledKeys;
    final colors = theme.logColors;
    final chips = [
      _TypeChip(
        label: 'All',
        count: widget.total,
        foreground: theme.textColor,
        selected: selected.isEmpty,
        onTap: () =>
            controller.filter = controller.filter.copyWith(enabledKeys: []),
      ),
      for (final entry in widget.counts.entries)
        _TypeChip(
          label: widget.settings.getTitleByKey(entry.key),
          count: entry.value,
          foreground: theme.textColor,
          accent: colors.getByKey(entry.key),
          selected: selected.contains(entry.key),
          onTap: () => selected.contains(entry.key)
              ? controller.removeFilterKey(entry.key)
              : controller.addFilterKey(entry.key),
        ),
    ];

    return Material(
      color: theme.backgroundColor,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _searchField(theme),
                if (widget.counts.isNotEmpty || selected.isNotEmpty)
                  _filterStrip(chips)
                else
                  const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _filterStrip(List<Widget> chips) {
    final foreground = widget.theme.textColor;
    final background = widget.theme.backgroundColor;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: _expanded
              ? Wrap(spacing: 5, children: chips)
              : NotificationListener<ScrollMetricsNotification>(
                  onNotification: (notification) {
                    final metrics = notification.metrics;
                    // Measure against the full row even while the toggle is visible.
                    final overflows =
                        metrics.maxScrollExtent >
                        (_overflows ? _toggleWidth + _fadeWidth : 0);
                    if (overflows != _overflows) {
                      setState(() => _overflows = overflows);
                    }
                    return false;
                  },
                  child: Stack(
                    children: [
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsetsDirectional.only(
                          end: _overflows ? _fadeWidth : 0,
                        ),
                        child: Material(
                          type: MaterialType.transparency,
                          child: Row(spacing: 5, children: chips),
                        ),
                      ),
                      if (_overflows)
                        PositionedDirectional(
                          end: 0,
                          top: 0,
                          bottom: 0,
                          width: _fadeWidth,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: AlignmentDirectional.centerStart,
                                  end: AlignmentDirectional.centerEnd,
                                  colors: [
                                    background.withValues(alpha: 0),
                                    background,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
        ),
        if (_expanded || _overflows)
          SizedBox(
            width: _toggleWidth,
            height: 38,
            child: IconButton(
              tooltip: _expanded ? 'Collapse filters' : 'Show all filters',
              onPressed: () => setState(() => _expanded = !_expanded),
              color: foreground,
              padding: EdgeInsets.zero,
              icon: Icon(
                _expanded
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
                size: 20,
              ),
            ),
          ),
      ],
    );
  }

  Widget _searchField(TalkerScreenTheme theme) {
    final muted = theme.textColor.withValues(alpha: 0.7);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: theme.textColor.withValues(alpha: 0.19)),
    );
    const iconBox = BoxConstraints(minWidth: 36, minHeight: 36);
    return TextField(
      controller: _search,
      onChanged: widget.controller.updateFilterSearchQuery,
      textInputAction: TextInputAction.search,
      cursorColor: theme.textColor,
      style: TextStyle(color: theme.textColor, fontSize: 14),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: theme.cardColor,
        hintText: 'Search logs',
        hintStyle: TextStyle(color: muted, fontSize: 14),
        enabledBorder: border,
        focusedBorder: border.copyWith(borderSide: BorderSide(color: muted)),
        contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
        prefixIconConstraints: iconBox,
        prefixIcon: Icon(Icons.search_rounded, color: muted, size: 18),
        suffixIconConstraints: iconBox,
        suffixIcon: _search.text.isEmpty
            ? null
            : SizedBox.square(
                dimension: 36,
                child: IconButton(
                  tooltip: 'Clear search',
                  onPressed: () {
                    _search.clear();
                    widget.controller.updateFilterSearchQuery('');
                  },
                  padding: EdgeInsets.zero,
                  constraints: iconBox,
                  icon: Icon(Icons.close_rounded, color: muted, size: 17),
                ),
              ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.count,
    required this.foreground,
    required this.selected,
    required this.onTap,
    this.accent,
  });

  final String label;
  final int count;
  final Color foreground;
  final Color? accent;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = accent ?? foreground;
    final radius = BorderRadius.circular(6);
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Ink(
            decoration: BoxDecoration(
              color: selected
                  ? color.withValues(alpha: 0.14)
                  : foreground.withValues(alpha: 0.045),
              borderRadius: radius,
              border: Border.all(
                color: selected
                    ? color.withValues(alpha: 0.55)
                    : foreground.withValues(alpha: 0.13),
              ),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 24),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (accent != null) ...[
                      SizedBox.square(
                        dimension: 12,
                        child: selected
                            ? Icon(
                                Icons.check_rounded,
                                color: foreground,
                                size: 12,
                              )
                            : Center(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const SizedBox.square(dimension: 6),
                                ),
                              ),
                      ),
                      const SizedBox(width: 3),
                    ],
                    Flexible(
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.2,
                          fontWeight: FontWeight.w500,
                          color: foreground,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.2,
                        color: foreground.withValues(alpha: 0.72),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
