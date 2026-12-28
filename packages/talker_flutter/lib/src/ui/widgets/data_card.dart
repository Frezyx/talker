import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/talker_flutter.dart';

import 'http_log.dart';

enum TalkerLogDensity {
  compact('Compact'),
  comfortable('Comfortable'),
  detailed('Detailed');

  const TalkerLogDensity(this.label);
  final String label;
}

class TalkerDataCard extends StatefulWidget {
  const TalkerDataCard({
    Key? key,
    required this.data,
    this.onCopyTap,
    this.onTap,
    this.expanded = true,
    this.margin,
    required this.color,
    this.backgroundColor = defaultCardBackgroundColor,
    this.textColor,
    this.searchQuery,
    this.matchCase = false,
    this.repeatCount = 1,
    this.density = TalkerLogDensity.comfortable,
    this.interval,
  }) : super(key: key);

  final TalkerData data;
  final VoidCallback? onCopyTap;
  final VoidCallback? onTap;
  final bool expanded;
  final EdgeInsets? margin;
  final Color color;
  final Color backgroundColor;
  final Color? textColor;

  /// Literal query highlighted in the message and expanded details.
  final String? searchQuery;
  final bool matchCase;
  final int repeatCount;
  final TalkerLogDensity density;
  final Duration? interval;

  @override
  State<TalkerDataCard> createState() => _TalkerDataCardState();
}

class _TalkerDataCardState extends State<TalkerDataCard> {
  var _expanded = false;
  final _openSections = <int>{};
  bool _fullStack = false;
  bool get _detailed => widget.density == TalkerLogDensity.detailed;

  RegExp? get _query {
    final query = widget.searchQuery;
    if (query == null || query.isEmpty) return null;
    return RegExp(RegExp.escape(query), caseSensitive: widget.matchCase);
  }

  @override
  void initState() {
    _expanded = widget.expanded;
    super.initState();
  }

  @override
  void didUpdateWidget(covariant TalkerDataCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expanded != widget.expanded ||
        oldWidget.data != widget.data ||
        oldWidget.density != widget.density ||
        oldWidget.searchQuery != widget.searchQuery ||
        oldWidget.matchCase != widget.matchCase) {
      _expanded = widget.expanded;
      _openSections.clear();
      _fullStack = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark =
        ThemeData.estimateBrightnessForColor(widget.backgroundColor) ==
        Brightness.dark;
    final foreground =
        widget.textColor ?? (dark ? Colors.white : Colors.black87);
    final secondary = foreground.withValues(alpha: 0.7);
    final accent = Color.lerp(widget.color, foreground, dark ? 0.36 : 0.55)!;
    final bodyStyle = TextStyle(
      color: foreground,
      fontSize: 12.5,
      height: 1.3,
      letterSpacing: 0,
      fontFamily: 'monospace',
    );
    final content = _content;
    return Padding(
      padding: widget.margin ?? EdgeInsets.zero,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Material(
              color: widget.backgroundColor,
              shape: Border(
                bottom: BorderSide(color: foreground.withValues(alpha: 0.12)),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) => _entry(
                  context,
                  constraints.maxWidth,
                  content,
                  bodyStyle,
                  secondary,
                  accent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const double _copyWidth = 44;
  static const double _stripeWidth = 3;
  static const _insets = EdgeInsetsDirectional.only(start: 9, end: 8);

  Widget _entry(
    BuildContext context,
    double width,
    _LogContent content,
    TextStyle style,
    Color secondary,
    Color accent,
  ) {
    final data = widget.data;
    final http = HttpLog.parse(data.key, content.message);
    final message = http?.url ?? content.message;
    final compact = widget.density == TalkerLogDensity.compact && !_expanded;
    final messageStyle = data.exception != null || data.error != null
        ? style.copyWith(fontWeight: FontWeight.w600)
        : style;
    final hasDetails =
        content.errorType != null ||
        content.errorMessage != null ||
        (data.stackTrace != null && data.stackTrace != StackTrace.empty);
    final messageWidth =
        width -
        _insets.horizontal -
        _stripeWidth -
        (widget.onCopyTap == null ? 0 : _copyWidth);
    final canExpand =
        widget.onTap == null &&
        (widget.density == TalkerLogDensity.compact ||
            hasDetails ||
            (http?.sections.isNotEmpty ?? false) ||
            _wraps(context, message, messageStyle, messageWidth));
    final clickable = canExpand || widget.onTap != null;
    return Semantics(
      expanded: canExpand ? _expanded : null,
      child: InkWell(
        onTap: clickable ? _onTap : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: compact
                  ? CrossAxisAlignment.center
                  : CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: _insets,
                    decoration: BoxDecoration(
                      border: BorderDirectional(
                        start: BorderSide(
                          color: widget.color,
                          width: _stripeWidth,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (compact)
                          _logText(
                            message,
                            style,
                            maxLines: 1,
                            prefix: [
                              TextSpan(
                                text: '${_timestamp(data.time)}  ',
                                style: TextStyle(color: secondary),
                              ),
                              TextSpan(
                                text: '${data.title ?? data.key ?? 'Log'}  ',
                                style: TextStyle(color: accent),
                              ),
                              if (widget.repeatCount > 1)
                                TextSpan(text: '×${widget.repeatCount}  '),
                              if (http != null)
                                TextSpan(
                                  text:
                                      '${[http.method, ?http.status, ?http.time].join(' ')}  ',
                                ),
                            ],
                          )
                        else
                          _metadata(secondary, accent, clickable, http, style),
                        if (!compact && message.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          _logText(
                            message,
                            messageStyle,
                            maxLines: _expanded ? null : 1,
                          ),
                          if (_expanded && http != null)
                            for (final (i, section) in http.sections.indexed)
                              _httpField(i, section, style, secondary),
                        ],
                      ],
                    ),
                  ),
                ),
                if (widget.onCopyTap != null)
                  SizedBox.square(
                    dimension: compact ? 32 : _copyWidth,
                    child: IconButton(
                      tooltip: 'Copy log',
                      onPressed: widget.onCopyTap,
                      padding: EdgeInsets.zero,
                      icon: Icon(
                        Icons.copy_rounded,
                        color: secondary,
                        size: 16,
                      ),
                    ),
                  ),
              ],
            ),
            if (_expanded && hasDetails) _details(content, style, secondary),
          ],
        ),
      ),
    );
  }

  Widget _metadata(
    Color secondary,
    Color accent,
    bool clickable,
    HttpLog? http,
    TextStyle style,
  ) {
    final data = widget.data;
    TextStyle badge(Color color) => style.copyWith(
      color: Color.lerp(color, style.color, 0.4),
      fontWeight: FontWeight.w600,
      fontSize: 12,
    );
    return Wrap(
      spacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          _timestamp(data.time),
          style: TextStyle(
            color: secondary,
            fontSize: 11.5,
            height: 1.25,
            fontFamily: 'monospace',
            letterSpacing: 0,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: _logText(
                data.title ?? data.key ?? 'Log',
                TextStyle(
                  color: accent,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
            ),
            if (clickable) ...[
              const SizedBox(width: 3),
              Icon(
                widget.onTap != null
                    ? Icons.chevron_right_rounded
                    : _expanded
                    ? Icons.keyboard_arrow_up_rounded
                    : Icons.keyboard_arrow_down_rounded,
                size: 15,
                color: secondary,
              ),
            ],
          ],
        ),
        if (widget.repeatCount > 1)
          Text('×${widget.repeatCount}', style: badge(accent)),
        if (http != null) ...[
          _logText(http.method, badge(http.methodColor)),
          if (http.status != null)
            _logText(http.status!, badge(http.statusColor)),
          if (http.time != null)
            _logText(http.time!, style.copyWith(color: secondary)),
        ],
      ],
    );
  }

  Widget _httpField(
    int i,
    (String, String) section,
    TextStyle style,
    Color secondary,
  ) {
    final (label, value) = section;
    if (label == 'Message') return _logText(value, style);
    final match = _query?.hasMatch(value) ?? false;
    final open = _openSections.contains(i) != (_detailed || match);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _disclosure(
          label,
          open,
          secondary,
          () => setState(() {
            if (!_openSections.remove(i)) _openSections.add(i);
          }),
        ),
        if (open)
          match
              ? _logText(value, style)
              : Text.rich(HttpLog.formatted(value, style.color!), style: style),
      ],
    );
  }

  Widget _disclosure(
    String label,
    bool open,
    Color color,
    VoidCallback toggle,
  ) {
    return Semantics(
      expanded: open,
      button: true,
      child: InkWell(
        onTap: toggle,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Icon(
                open ? Icons.expand_more : Icons.chevron_right,
                size: 16,
                color: color,
              ),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _details(_LogContent content, TextStyle style, Color secondary) {
    final errorType = content.errorType;
    final errorMessage = content.errorMessage;
    final stack = widget.data.stackTrace;
    return Container(
      margin: const EdgeInsetsDirectional.only(start: 12, end: 6, bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: secondary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          if (errorType != null)
            Text(
              'Type: $errorType',
              style: style.copyWith(color: secondary, fontSize: 12),
            ),
          if (errorMessage != null) _logText(errorMessage, style),
          if (stack != null && stack != StackTrace.empty)
            _stackTrace(stack, style.copyWith(fontSize: 12), secondary),
        ],
      ),
    );
  }

  static final _frameworkFrame = RegExp(
    r'(?:^|[\s(])(?:dart:|dart-sdk/|package:flutter(?:_test)?/)',
  );

  Widget _stackTrace(StackTrace stack, TextStyle style, Color secondary) {
    const preview = 4;
    final lines = stack.toString().trimRight().split('\n');
    final full =
        _fullStack !=
        (_detailed || (_query?.hasMatch(stack.toString()) ?? false));
    final muted = style.copyWith(color: secondary);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in lines.take(full ? lines.length : preview))
          _logText(line, _frameworkFrame.hasMatch(line) ? muted : style),
        if (lines.length > preview)
          _disclosure(
            full
                ? 'Show fewer frames'
                : 'Show ${lines.length - preview} more frames',
            full,
            secondary,
            () => setState(() => _fullStack = !_fullStack),
          ),
      ],
    );
  }

  Widget _logText(
    String text,
    TextStyle style, {
    int? maxLines,
    List<TextSpan> prefix = const [],
  }) {
    final query = _query;
    if (query == null && prefix.isEmpty) {
      return Text(
        text,
        style: style,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
      );
    }
    final matches = query?.allMatches(text) ?? const <RegExpMatch>[];
    final spans = <TextSpan>[...prefix];
    var start = 0;
    for (final match in matches) {
      spans.add(TextSpan(text: text.substring(start, match.start)));
      spans.add(
        TextSpan(
          text: match[0],
          style: const TextStyle(
            color: Colors.black,
            backgroundColor: Colors.amberAccent,
          ),
        ),
      );
      start = match.end;
    }
    spans.add(TextSpan(text: text.substring(start)));
    return Text.rich(
      TextSpan(children: spans),
      style: style,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }

  bool _wraps(
    BuildContext context,
    String text,
    TextStyle style,
    double width,
  ) {
    if (text.isEmpty) return false;
    if (text.contains('\n')) return true;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout(maxWidth: width.clamp(0, double.infinity));
    final wraps = painter.didExceedMaxLines;
    painter.dispose();
    return wraps;
  }

  String _timestamp(DateTime time) {
    String two(int value) => value.toString().padLeft(2, '0');
    final stamp =
        '${two(time.hour)}:${two(time.minute)}:${two(time.second)}.'
        '${time.millisecond.toString().padLeft(3, '0')}';
    final ms = widget.interval?.inMilliseconds;
    return ms == null ? stamp : '$stamp  ${ms < 0 ? '' : '+'}$ms ms';
  }

  void _onTap() {
    if (widget.onTap != null) {
      widget.onTap!();
      return;
    }
    setState(() => _expanded = !_expanded);
  }

  bool get _isHttp =>
      widget.data.key == TalkerKey.httpError ||
      widget.data.key == TalkerKey.httpRequest ||
      widget.data.key == TalkerKey.httpResponse;

  String get _message {
    final data = widget.data;
    if (_isHttp) {
      final text = data.generateTextMessage().trimRight();
      final prefix = '[${data.title}] ';
      return text.startsWith(prefix) ? text.substring(prefix.length) : text;
    }
    return data.displayMessage.trimRight();
  }

  _LogContent get _content {
    final message = _message;
    final error = widget.data.exception ?? widget.data.error;
    if (error == null) return _LogContent(message);

    final type = error.runtimeType.toString();
    // Its text repeats the log and ignores the logger's printError* settings.
    if (_isHttp) return _LogContent(message, errorType: type);

    var text = error.toString().trim();
    if (text.contains('Source stack:')) {
      text = 'Data: ${text.split('Source stack:').first.replaceAll('\n', '')}';
    }
    if (message.isNotEmpty) {
      return _LogContent(message, errorType: type, errorMessage: text);
    }
    if (text.isEmpty || text == "Instance of '$type'") {
      return _LogContent(type);
    }

    // Promote "DioException [connection error]" or the first line of the
    // failure when handle(error, stack) was called without a message.
    final heading = _bracketedHeading.firstMatch(text);
    final end = heading?.end ?? text.indexOf('\n');
    final title =
        heading?[1] ?? text.substring(0, end < 0 ? null : end).trimRight();
    final rest = end < 0 ? '' : text.substring(end).trimLeft();
    return _LogContent(
      title,
      errorType: title.startsWith(type) ? null : type,
      errorMessage: rest.isEmpty ? null : rest,
    );
  }

  static final _bracketedHeading = RegExp(r'^([\w.]+ \[[^\]\r\n]+\]):');
}

class _LogContent {
  const _LogContent(this.message, {this.errorType, this.errorMessage});

  final String message;
  final String? errorType;
  final String? errorMessage;
}
