import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/src/controller/controller.dart';
import 'package:talker_flutter/talker_flutter.dart';

class TalkerViewAppBar extends StatefulWidget {
  const TalkerViewAppBar({
    Key? key,
    required this.title,
    required this.leading,
    required this.talker,
    required this.talkerTheme,
    required this.controller,
    required this.keys,
    required this.uniqKeys,
    required this.onMonitorTap,
    required this.onSettingsTap,
    required this.onActionsTap,
    required this.onToggleKey,
  }) : super(key: key);

  final String? title;
  final Widget? leading;

  final Talker talker;
  final TalkerScreenTheme talkerTheme;

  final TalkerViewController controller;

  final List<String?> keys;
  final List<String?> uniqKeys;

  final VoidCallback onMonitorTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onActionsTap;

  final Function(String key, bool selected) onToggleKey;

  @override
  State<TalkerViewAppBar> createState() => _TalkerViewAppBarState();
}

class _TalkerViewAppBarState extends State<TalkerViewAppBar>
    with WidgetsBindingObserver {
  final GlobalKey _filtersRowKey = GlobalKey();
  final GlobalKey _searchTextFieldKey = GlobalKey();
  final Set<String> _selectedKeys = {};

  double? _spaceBarHeight;

  final double _defaultSpaceBarHeight = 194;

  final double _defaultToolbarHeight = 56;

  static const double _controlsSpacing = 8;
  static const double _controlsBottomPadding = 8;
  static const double _controlsTopPadding = 58;
  static const double _spaceBarClearance = 12;

  @override
  void initState() {
    WidgetsBinding.instance
      ..addObserver(this)
      ..addPostFrameCallback(_addPostFrameCallback);
    _selectedKeys.addAll(widget.talker.filter.enabledKeys);
    super.initState();
  }

  @override
  void didChangeMetrics() {
    _calculateHeight();
    super.didChangeMetrics();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _addPostFrameCallback(Duration timestamp) => _calculateHeight();

  void _calculateHeight() {
    if (!mounted) return;
    final filtersRenderBox =
        _filtersRowKey.currentContext?.findRenderObject() as RenderBox?;
    if (filtersRenderBox == null) return;

    final searchFieldRenderBox =
        _searchTextFieldKey.currentContext?.findRenderObject() as RenderBox?;
    if (searchFieldRenderBox == null) return;

    setState(() {
      _spaceBarHeight =
          searchFieldRenderBox.size.height +
          filtersRenderBox.size.height +
          _controlsTopPadding +
          _controlsSpacing +
          _controlsBottomPadding +
          _spaceBarClearance;
    });
  }

  @override
  Widget build(BuildContext context) {
    final uniqKeys = widget.uniqKeys.whereType<String>();
    return SliverAppBar(
      backgroundColor: widget.talkerTheme.backgroundColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      pinned: true,
      floating: true,
      expandedHeight: _spaceBarHeight ?? _defaultSpaceBarHeight,
      collapsedHeight: _defaultToolbarHeight,
      toolbarHeight: _defaultToolbarHeight,
      leading: widget.leading,
      iconTheme: IconThemeData(color: widget.talkerTheme.textColor),
      actions: [
        _MonitorButton(
          talker: widget.talker,
          onPressed: widget.onMonitorTap,
          talkerTheme: widget.talkerTheme,
        ),
        IconButton(
          tooltip: 'Log settings',
          onPressed: widget.onSettingsTap,
          icon: Icon(Icons.tune_rounded, color: widget.talkerTheme.textColor),
        ),
        IconButton(
          tooltip: 'More log actions',
          onPressed: widget.onActionsTap,
          icon: Icon(
            Icons.more_horiz_rounded,
            color: widget.talkerTheme.textColor,
          ),
        ),
        const SizedBox(width: 8),
      ],
      title: widget.title != null
          ? Text(
              widget.title!,
              style: TextStyle(
                color: widget.talkerTheme.textColor,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            )
          : null,
      flexibleSpace: FlexibleSpaceBar(
        collapseMode: CollapseMode.pin,
        background: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(
              top: _controlsTopPadding,
              bottom: _controlsBottomPadding,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: _SearchTextField(
                      key: _searchTextFieldKey,
                      controller: widget.controller,
                      talkerTheme: widget.talkerTheme,
                    ),
                  ),
                ),
                const SizedBox(height: _controlsSpacing),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        key: _filtersRowKey,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final key in uniqKeys) _buildFilterButton(key),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterButton(String key) {
    final selected = _selectedKeys.contains(key);
    final count = widget.keys.where((item) => item == key).length;
    final title = widget.talker.settings.getTitleByKey(key);
    final textColor = widget.talkerTheme.textColor;
    final accent = widget.talkerTheme.logColors.getByKey(key);
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Semantics(
        button: true,
        selected: selected,
        label: '$title, $count logs',
        child: Material(
          color: selected
              ? textColor.withValues(alpha: 0.12)
              : widget.talkerTheme.cardColor,
          shape: StadiumBorder(
            side: BorderSide(
              color: textColor.withValues(alpha: selected ? 0.7 : 0.25),
            ),
          ),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () {
              setState(() {
                if (selected) {
                  _selectedKeys.remove(key);
                } else {
                  _selectedKeys.add(key);
                }
              });
              widget.onToggleKey(key, !selected);
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (selected)
                      Icon(Icons.check_rounded, size: 16, color: textColor)
                    else
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                        child: const SizedBox.square(dimension: 8),
                      ),
                    const SizedBox(width: 6),
                    Text(
                      title,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 12.5,
                        fontWeight: selected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '$count',
                      style: TextStyle(
                        color: textColor.withValues(alpha: 0.78),
                        fontSize: 11.5,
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

class _SearchTextField extends StatelessWidget {
  const _SearchTextField({
    super.key,
    required this.talkerTheme,
    required this.controller,
  });

  final TalkerScreenTheme talkerTheme;
  final TalkerViewController controller;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextFormField(
        style: TextStyle(color: talkerTheme.textColor, fontSize: 14),
        onChanged: controller.updateFilterSearchQuery,
        decoration: InputDecoration(
          filled: true,
          fillColor: talkerTheme.cardColor,
          labelText: 'Search logs',
          labelStyle: TextStyle(color: talkerTheme.textColor),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: talkerTheme.textColor.withValues(alpha: 0.3),
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: talkerTheme.textColor, width: 1.5),
            borderRadius: BorderRadius.circular(10),
          ),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: talkerTheme.textColor,
            size: 20,
          ),
        ),
      ),
    );
  }
}

class _MonitorButton extends StatelessWidget {
  const _MonitorButton({
    Key? key,
    required this.talker,
    required this.onPressed,
    required this.talkerTheme,
  }) : super(key: key);

  final Talker talker;
  final TalkerScreenTheme talkerTheme;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TalkerBuilder(
      talker: talker,
      builder: (context, data) {
        final haveErrors = data
            .where((e) => e is TalkerError || e is TalkerException)
            .isNotEmpty;
        return Stack(
          children: [
            Center(
              child: IconButton(
                tooltip: 'Open log monitor',
                onPressed: onPressed,
                icon: Icon(
                  Icons.monitor_heart_outlined,
                  color: talkerTheme.textColor,
                ),
              ),
            ),
            if (haveErrors)
              Positioned(
                right: 6,
                top: 8,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  height: 7,
                  width: 7,
                ),
              ),
          ],
        );
      },
    );
  }
}
