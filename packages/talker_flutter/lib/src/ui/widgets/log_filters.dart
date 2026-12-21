import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/src/controller/controller.dart';
import 'package:talker_flutter/talker_flutter.dart';

const _chipSpacing = 5.0;

class LogFilters extends StatefulWidget {
  const LogFilters({
    super.key,
    required this.controller,
    required this.theme,
    required this.settings,
    required this.counts,
    required this.total,
    required this.resultIndex,
    required this.resultCount,
    required this.onResult,
  });

  final TalkerViewController controller;
  final TalkerScreenTheme theme;
  final TalkerSettings settings;
  final Map<String, int> counts;
  final int total;
  final int resultIndex;
  final int resultCount;
  final ValueChanged<int> onResult;

  @override
  State<LogFilters> createState() => _LogFiltersState();
}

class _LogFiltersState extends State<LogFilters> {
  late final _search = TextEditingController(
    text: widget.controller.filter.searchQuery,
  );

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
    final excluded = controller.filter.disabledKeys;
    final colors = theme.logColors;
    final chips = [
      _TypeChip(
        label: 'All',
        count: widget.total,
        foreground: theme.textColor,
        selected: selected.isEmpty && excluded.isEmpty,
        onTap: () => controller.filter = controller.filter.copyWith(
          enabledKeys: [],
          disabledKeys: [],
        ),
      ),
      for (final entry in widget.counts.entries)
        _TypeChip(
          label: widget.settings.getTitleByKey(entry.key),
          count: entry.value,
          foreground: theme.textColor,
          accent: colors.getByKey(entry.key),
          selected: selected.contains(entry.key),
          excluded: excluded.contains(entry.key),
          onLongPress: () => controller.toggleExcludedKey(entry.key),
          onTap: () => excluded.contains(entry.key)
              ? controller.toggleExcludedKey(entry.key)
              : selected.contains(entry.key)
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
                if (_search.text.isNotEmpty) _searchActions(theme),
                if (widget.counts.isNotEmpty || selected.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8 - _chipSpacing / 2,
                    ),
                    child: Wrap(spacing: _chipSpacing, children: chips),
                  )
                else
                  const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _searchActions(TalkerScreenTheme theme) {
    final count = widget.resultCount;
    final i = widget.resultIndex;
    final summary = count == 1 ? '1 result' : '$count results';
    final color = theme.textColor;
    final controller = widget.controller;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        IconButton(
          tooltip: 'Match case',
          isSelected: controller.matchCase,
          style: IconButton.styleFrom(
            backgroundColor: controller.matchCase
                ? color.withValues(alpha: 0.2)
                : null,
          ),
          onPressed: controller.toggleMatchCase,
          icon: Icon(Icons.text_fields, color: color, size: 19),
        ),
        TextButton(
          onPressed: i < 0 ? null : () => widget.onResult(-1),
          child: Text(
            i < 0 ? summary : '${i + 1} / $count · Show all',
            style: TextStyle(color: color),
          ),
        ),
        for (final next in [false, true])
          IconButton(
            tooltip: next ? 'Next result' : 'Previous result',
            onPressed: count == 0
                ? null
                : () => widget.onResult(
                    (next ? i + 1 : (i < 0 ? 0 : i) - 1) % count,
                  ),
            icon: Icon(
              next ? Icons.arrow_downward : Icons.arrow_upward,
              size: 17,
            ),
            color: color,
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
    this.onLongPress,
    this.excluded = false,
  });

  final String label;
  final int count;
  final Color foreground;
  final Color? accent;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool excluded;

  static const _height = 32.0;

  // Choose the higher-contrast text color for each selected log category.
  static Color _onFill(Color fill) =>
      fill.computeLuminance() > 0.179 ? Colors.black : Colors.white;

  @override
  Widget build(BuildContext context) {
    final color = accent ?? foreground;
    final fill = selected
        ? Color.lerp(color, foreground, 0.22)!.withValues(alpha: 1)
        : foreground.withValues(alpha: 0.045);
    final labelColor = selected ? _onFill(fill) : foreground;
    final radius = BorderRadius.circular(6);
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: radius,
        child: Padding(
          // Keep the gap between rows tappable, half on each chip.
          padding: const EdgeInsets.symmetric(vertical: _chipSpacing / 2),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _height),
            child: Ink(
              decoration: BoxDecoration(
                color: fill,
                borderRadius: radius,
                border: Border.all(
                  color: selected ? fill : foreground.withValues(alpha: 0.13),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (accent != null) ...[
                      SizedBox.square(
                        dimension: 14,
                        child: selected || excluded
                            ? Icon(
                                excluded ? Icons.block : Icons.check_rounded,
                                color: labelColor,
                                size: 14,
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
                          decoration: excluded
                              ? TextDecoration.lineThrough
                              : null,
                          fontWeight: FontWeight.w500,
                          color: labelColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '$count',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.2,
                        color: selected
                            ? labelColor
                            : foreground.withValues(alpha: 0.72),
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
